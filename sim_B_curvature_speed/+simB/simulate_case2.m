function sim = simulate_case2(Vx)
%SIMULATE_CASE2 Reproduce Section 5.2 at 10 or 20 m/s on dry asphalt.
% Response rows are PID, BL-SMC, SMLC, and RSMLC. The state order is
% lateral error (m), lateral error rate (m/s), yaw error (rad), and its rate.
if nargin < 1
    Vx = 20;
end
validateattributes(Vx, {'numeric'}, {'real','scalar','finite','positive'}, ...
    mfilename, 'Vx');
Vx = double(Vx);
period_pp = 0.001;
dt = period_pp;

% Two adjoining semicircles sampled in arc length at the prescribed speed.
radius1 = 100;
radius2 = 50;
switchDistance = pi * radius1;
pathLength = pi * (radius1 + radius2);
switchTime = switchDistance / Vx;
T = floor(pathLength / (Vx * period_pp));
duration_sim = T * period_pp;
t_simp = 0:period_pp:duration_sim;
distance = Vx * t_simp;
secondArc = distance >= switchDistance;
switchIndex = find(secondArc, 1, 'first');

theta1 = pi - distance(~secondArc) / radius1;
theta2 = pi + (distance(secondArc) - switchDistance) / radius2;
x_ref = [-radius1 + radius1*cos(theta1), radius2 + radius2*cos(theta2)];
% Reflect the adjoining arcs so their signed curvatures are +0.01, -0.02.
y_ref = -[radius1*sin(theta1), radius2*sin(theta2)];
kappa = ones(size(t_simp)) / radius1;
kappa(secondArc) = -1 / radius2;
yawRateRef = Vx * kappa;

% Table 1 nominal model and the actual plant used by all four controllers.
mNominal = 980;
m = mNominal;
Iz = 1300;
Lf = 1.05;
Lr = 1.32;
Cf = 80000;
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
b21 = 2*Cf / m;
b41 = 2*Cf*Lf / Iz;
c21 = a24 - Vx;
c41 = a44;
A = [0 1 0 0; 0 a22 a23 a24; 0 0 0 1; 0 a42 a43 a44];
B1 = [0; b21; 0; b41];
B2 = [0; c21; 0; c41];

Lamda1 = 5.0;
aa = 0.0065;
bb = 0.0085;
eps_s = 1e-4;
alpha_Do = 0.15;
beta_Do = 0.20;
b21_nom = 2*80000/mNominal;
steeringLimit = pi/4;

pidWeights = [0.7; 0.3];
pidKp = [5.85; 1];
pidKd = [2.45; 0];
pidKi = [0.05; 0];

% BL-SMC uses fixed nominal tire stiffness, as specified in Section 5.2.
lambdaSMC = 5;
CfNominalSMC = 50000;
bNominalSMC = 2*CfNominalSMC/mNominal;
switchingGain = 30.0;
switchingOffset = 0.01;
boundaryLayer = 0.25;

initialState = [-0.3; 0; 0; 0];
N = numel(t_simp);
states = zeros(4,4,N);
states(:,:,1) = repmat(initialState, 1, 4);
steering = zeros(4,N);
rawSteering = zeros(4,N);
S1_ASMC = zeros(1,N);
S1_ASMC_Do = zeros(1,N);
S1_ASMC(1) = Lamda1 * initialState(1);
S1_ASMC_Do(1) = S1_ASMC(1);
q = zeros(1,N-1);
q_Do = zeros(1,N-1);
G = zeros(1,N-1);
rawDelta = zeros(1,N-1);
rawDelta_Do = zeros(1,N-1);
delta_u = zeros(1,N);
pidIntegral = zeros(2,N);

for k = 1:N-1
    state = states(:,:,k);
    nextState = state + dt * (A*state + B1*steering(:,k).' + B2*yawRateRef(k));
    % Keep physical yaw rate continuous when the reference yaw rate jumps.
    nextState(4,:) = nextState(4,:) - (yawRateRef(k+1) - yawRateRef(k));
    states(:,:,k+1) = nextState;

    % RSMLC, using the finite difference from k to k+1 at time k+1.
    S1_ASMC(k+1) = nextState(2,4) + Lamda1*nextState(1,4);
    q(k) = (0.5*S1_ASMC(k+1)^2 - 0.5*S1_ASMC(k)^2) / dt;
    if abs(S1_ASMC(k+1)) < eps_s
        rawDelta(k) = 0;
    else
        rawDelta(k) = (aa*q(k) + bb*abs(q(k))) / S1_ASMC(k+1);
    end
    delta_u(k+1) = min(steeringLimit, max(-steeringLimit, rawDelta(k)));
    rawSteering(4,k+1) = steering(4,k) - delta_u(k+1);
    steering(4,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(4,k+1)));

    % Evaluate the residual at the new state with the previous steering.
    lateralAccel = A(2,:)*nextState(:,4) + b21*steering(4,k) + c21*yawRateRef(k+1);
    G(k) = S1_ASMC(k+1) * (lateralAccel + Lamda1*nextState(2,4));

    % Conventional SMLC uses the fixed dry-road nominal input gain.
    S1_ASMC_Do(k+1) = nextState(2,3) + Lamda1*nextState(1,3);
    q_Do(k) = (0.5*S1_ASMC_Do(k+1)^2 - 0.5*S1_ASMC_Do(k)^2) / dt;
    if abs(S1_ASMC_Do(k+1)) < 1e-9
        rawDelta_Do(k) = 0;
    else
        rawDelta_Do(k) = (alpha_Do*q_Do(k) + beta_Do*abs(q_Do(k))) / ...
            (b21_nom*S1_ASMC_Do(k+1));
    end
    rawSteering(3,k+1) = steering(3,k) - rawDelta_Do(k);
    steering(3,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(3,k+1)));

    % Left-rectangle PID integration over [t(k), t(k+1)).
    pidIntegral(:,k+1) = pidIntegral(:,k) + dt*state([1,3],1);
    rawSteering(1,k+1) = -(pidWeights.'*(pidKp.*nextState([1,3],1) ...
        + pidKd.*nextState([2,4],1) + pidKi.*pidIntegral(:,k+1)));
    steering(1,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(1,k+1)));

    sSMC = nextState(2,2) + lambdaSMC*nextState(1,2);
    satSMC = min(1, max(-1, sSMC/boundaryLayer));
    rawSteering(2,k+1) = (-switchingGain - lambdaSMC*abs(nextState(2,2)) ...
        - switchingOffset)*satSMC/bNominalSMC;
    steering(2,k+1) = min(steeringLimit, max(-steeringLimit, rawSteering(2,k+1)));
end

sim.t = t_simp;
sim.dt = dt;
sim.speed = Vx;
sim.duration = duration_sim;
sim.pathLength = pathLength;
sim.switchTime = switchTime;
sim.switchIndex = switchIndex;
sim.kappa = kappa;
sim.xRef = x_ref;
sim.yRef = y_ref;
sim.initialState = initialState;
sim.vehicle = struct('m',m,'Iz',Iz,'Lf',Lf,'Lr',Lr,'Cf',Cf,'Cr',Cr);
sim.controllerNames = {'PID','BL-SMC','SMLC','RSMLC'};
sim.baselineLimit = steeringLimit;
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
    'limit',steeringLimit,'b',b21,'b0',0.99*b21);
sim.smlc = struct('s',S1_ASMC_Do,'q',q_Do,'rawIncrement',rawDelta_Do, ...
    'rawSteering',rawSteering(3,2:end),'alpha',alpha_Do,'beta',beta_Do, ...
    'limit',steeringLimit,'bNominal',b21_nom);
sim.blSmc = struct('lambda',lambdaSMC,'boundaryLayer',boundaryLayer, ...
    'switchingGain',switchingGain,'switchingOffset',switchingOffset, ...
    'CfNominal',CfNominalSMC,'boundaryFunction','sat');

end
