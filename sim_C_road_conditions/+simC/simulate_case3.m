function sim = simulate_case3()
%SIMULATE_CASE3 Section 5.3: four controllers on six connected arcs.
% State order: [e1, de1/dt, e2, de2/dt] in m, m/s, rad, rad/s.
% Explicit Euler sampling and both steering limits follow the paper.
Vx = 14;
pidKd1 = 2.45;
kappaMax = 0.010;

period_pp = 0.001;
dt = period_pp;
duration_sim = 30;
t_simp = 0:dt:duration_sim;
N = numel(t_simp);

% Six tangent-continuous 5 s circular arcs; exact reference geometry.
[xRef,yRef,headingRef,kappa,yawRateRef]=simC.arc_reference(t_simp,Vx,kappaMax);

% The coefficient at sample k is held over [t(k), t(k+1)).
switchTimes = [10, 20];
switchIndices = round(switchTimes/dt) + 1;
roadId = ones(1,N);
roadId(switchIndices(1):end) = 2;
roadId(switchIndices(2):end) = 3;
surfaceCf = [80000, 40000, 7500];

m = 980;
Iz = 1300;
Lf = 1.05;
Lr = 1.32;
[A, B1, B2] = deal(zeros(4,4,3), zeros(4,3), zeros(4,3));
for roadIndex = 1:numel(surfaceCf)
    Cf = surfaceCf(roadIndex);
    Cr = Cf;
    tireSum = 2*Cf + 2*Cr;
    tireMoment = 2*Cf*Lf - 2*Cr*Lr;
    tireInertia = 2*Cf*Lf^2 + 2*Cr*Lr^2;
    a22 = -tireSum / (m*Vx);
    a23 = tireSum / m;
    a24 = -tireMoment / (m*Vx);
    a42 = -tireMoment / (Iz*Vx);
    a43 = tireMoment / Iz;
    a44 = -tireInertia / (Iz*Vx);
    A(:,:,roadIndex) = [0 1 0 0; 0 a22 a23 a24; 0 0 0 1; 0 a42 a43 a44];
    B1(:,roadIndex) = [0; 2*Cf/m; 0; 2*Cf*Lf/Iz];
    B2(:,roadIndex) = [0; a24 - Vx; 0; a44];
end

Lamda1 = 5.0;
aa = 0.0065;
bb = 0.0085;
eps_s = 1e-4;
alpha_Do = 0.15;
beta_Do = 0.20;
b21_nom = 2*80000/m;   % Fixed dry-road gain for the unknown-road SMLC.
steeringLimit = pi/4;

% Section 5.2 PID coefficients; integral units are m*s and rad*s.
pidWeights = [0.7; 0.3];
pidKp = [5.85; 1];
pidKd = [abs(double(pidKd1)); 0];
pidKi = [0.05; 0];

% Section 5.2 boundary-layer SMC with fixed nominal tire stiffness.
lambdaSMC = 5;
CfNominalSMC = 50000;
bNominalSMC = 2*CfNominalSMC/m;
switchingGain = 30.0;
switchingOffset = 0.01;
boundaryLayer = 0.25;

initialState = [-0.3; 0; -0.001; 0];
states = zeros(4,4,N);
states(:,:,1) = repmat(initialState,1,4);
steering = zeros(4,N);
rawSteering = zeros(4,N);
S1_ASMC = zeros(1,N);
S1_ASMC_Do = zeros(1,N);
S1_ASMC(1) = Lamda1*initialState(1);
S1_ASMC_Do(1) = S1_ASMC(1);
q = zeros(1,N-1);
q_Do = zeros(1,N-1);
G = zeros(1,N-1);
rawDelta = zeros(1,N-1);
rawDelta_Do = zeros(1,N-1);
delta_u = zeros(1,N);
pidIntegral = zeros(2,N);

for k = 1:N-1
    roadIndex = roadId(k);
    state = states(:,:,k);
    nextState = state + dt*(A(:,:,roadIndex)*state ...
        + B1(:,roadIndex)*steering(:,k).' + B2(:,roadIndex)*yawRateRef(k));
    % Preserve physical yaw-rate continuity at the reference jumps.
    nextState(4,:) = nextState(4,:) - (yawRateRef(k+1)-yawRateRef(k));
    states(:,:,k+1) = nextState;

    S1_ASMC(k+1) = nextState(2,4) + Lamda1*nextState(1,4);
    q(k) = (0.5*S1_ASMC(k+1)^2 - 0.5*S1_ASMC(k)^2)/dt;
    if abs(S1_ASMC(k+1)) >= eps_s
        rawDelta(k) = (aa*q(k) + bb*abs(q(k)))/S1_ASMC(k+1);
    end
    delta_u(k+1) = min(steeringLimit, max(-steeringLimit, rawDelta(k)));
    rawSteering(4,k+1) = steering(4,k) - delta_u(k+1);
    steering(4,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(4,k+1)));

    % Evaluate the residual at the new state and road with previous steering.
    nextRoad = roadId(k+1);
    lateralAccel = A(2,:,nextRoad)*nextState(:,4) ...
        + B1(2,nextRoad)*steering(4,k) + B2(2,nextRoad)*yawRateRef(k+1);
    G(k) = S1_ASMC(k+1)*(lateralAccel + Lamda1*nextState(2,4));

    S1_ASMC_Do(k+1) = nextState(2,3) + Lamda1*nextState(1,3);
    q_Do(k) = (0.5*S1_ASMC_Do(k+1)^2 - 0.5*S1_ASMC_Do(k)^2)/dt;
    if abs(S1_ASMC_Do(k+1)) >= 1e-9
        rawDelta_Do(k) = (alpha_Do*q_Do(k) + beta_Do*abs(q_Do(k))) ...
            / (b21_nom*S1_ASMC_Do(k+1));
    end
    rawSteering(3,k+1) = steering(3,k) - rawDelta_Do(k);
    steering(3,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(3,k+1)));

    % Left-rectangle PID integration over [t(k), t(k+1)).
    pidIntegral(:,k+1) = pidIntegral(:,k) + dt*state([1,3],1);
    rawSteering(1,k+1) = -(pidWeights.'*(pidKp.*nextState([1,3],1) ...
        + pidKd.*nextState([2,4],1) + pidKi.*pidIntegral(:,k+1)));
    steering(1,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(1,k+1)));

    sSMC = nextState(2,2) + lambdaSMC*nextState(1,2);
    satSMC = min(1,max(-1,sSMC/boundaryLayer));
    rawSteering(2,k+1) = (-switchingGain - lambdaSMC*abs(nextState(2,2)) ...
        - switchingOffset)*satSMC/bNominalSMC;
    steering(2,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(2,k+1)));
end

sim.t = t_simp;
sim.dt = dt;
sim.speed = Vx;
sim.duration = duration_sim;
sim.switchTimes = switchTimes;
sim.switchIndices = switchIndices;
sim.roadId = roadId;
sim.Cf = surfaceCf(roadId);
sim.Cr = sim.Cf;
sim.b21 = B1(2,roadId);
sim.kappa = kappa;
sim.xRef = xRef;
sim.yRef = yRef;
sim.yawRateRef = yawRateRef;
sim.headingRef = headingRef;
sim.reference = struct('distance',Vx*t_simp,'heading',headingRef, ...
    'pathType','Connected circular arcs','radius',1/kappaMax,'kappa0',kappaMax, ...
    'arcDuration',5,'arcCount',6,'curvatureSwitchTimes',[5,10,15,20,25], ...
    'continuousYawAccelerationUsed',false,'initialHeading',0);
sim.initialState = initialState;
sim.vehicle = struct('m',m,'Iz',Iz,'Lf',Lf,'Lr',Lr);
sim.controllerNames = {'PID','BL-SMC','SMLC','RSMLC'};
sim.saturationLimits = repmat(steeringLimit, 4, 1);
sim.e1 = reshape(states(1,:,:), 4, N);
sim.e1Dot = reshape(states(2,:,:), 4, N);
sim.e2 = reshape(states(3,:,:), 4, N);
sim.e2Dot = reshape(states(4,:,:), 4, N);
sim.u = steering;
sim.rawSteering = rawSteering;
sim.pid = struct('weights',pidWeights,'kp',pidKp,'ki',pidKi,'kd',pidKd, ...
    'integralError',pidIntegral);
sim.rsmlc = struct('s',S1_ASMC,'q',q,'G',G,'rawIncrement',rawDelta, ...
    'increment',delta_u(2:end),'rawSteering',rawSteering(4,2:end), ...
    'lambda',Lamda1,'eta1',aa,'eta2',bb,'epsS',eps_s, ...
    'limit',steeringLimit,'b0',80, ...
    'b0CertifiedInterval',[0,20]);
% b0 is a constant prior lower bound for the dry/wet interval [0,20) s.
% sim.b21 is the instantaneous input gain; the ice segment violates b>=b0.
sim.smlc = struct('s',S1_ASMC_Do,'q',q_Do,'rawIncrement',rawDelta_Do, ...
    'rawSteering',rawSteering(3,2:end),'alpha',alpha_Do,'beta',beta_Do, ...
    'limit',steeringLimit,'bNominal',b21_nom);
sim.blSmc = struct('lambda',lambdaSMC,'boundaryLayer',boundaryLayer, ...
    'switchingGain',switchingGain,'switchingOffset',switchingOffset, ...
    'CfNominal',CfNominalSMC,'boundaryFunction','sat');

end
