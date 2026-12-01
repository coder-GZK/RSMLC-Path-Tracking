function sim = simulate()
%SIMULATE Section 5.1: circular tracking using explicit Euler at 1 ms.
% Controller rows are SMLC and RSMLC; steering and yaw are in radians.
period_pp = 0.001;
dt = period_pp;
duration_sim = 10;
t_simp = 0:dt:duration_sim;
sampleCount = numel(t_simp);
initialState = [-0.45;0;0;0];
m = 980;
Iz = 1300;
Lf = 1.05;
Lr = 1.32;
Cf = 80000;
Cr = 80000;
Vx_1 = 20;
radius = 100;
yawRate = Vx_1/radius;

Lamda1 = 5.0;
aa = 0.0065;
bb = 0.0085;
eps_s = 1e-4;
alpha_Do = 0.15;
beta_Do = 0.20;
epsSmlc = 1e-9;
limit_delta_u = pi/4;
b21_nom = 2*80000/m;

% Lateral-yaw error dynamics on the fixed dry-asphalt plant.
a22 = -1*(2*Cf+2*Cr)/(m*Vx_1);
a23 = (2*Cf+2*Cr)/m;
a24 = (-2*Cf*Lf+2*Cr*Lr)/(m*Vx_1);
a42 = -1*(2*Cf*Lf-2*Cr*Lr)/(Iz*Vx_1);
a43 = (2*Cf*Lf-2*Cr*Lr)/Iz;
a44 = -(2*Cf*Lf*Lf+2*Cr*Lr*Lr)/(Iz*Vx_1);
b21 = 2*Cf/m;
b41 = 2*Cf*Lf/Iz;
c21 = (-1*(2*Cf*Lf-2*Cr*Lr))/(m*Vx_1)-Vx_1;
c41 = -1*(2*Cf*Lf*Lf+2*Cr*Lr*Lr)/(Iz*Vx_1);
A = [0,1,0,0;0,a22,a23,a24;0,0,0,1;0,a42,a43,a44];
B1 = [0;b21;0;b41];
B2 = [0;c21;0;c41];

state = repmat(initialState,1,2);
lateralError = zeros(2,sampleCount);
lateralError(:,1) = initialState(1);
yawError = zeros(2,sampleCount);
yawError(:,1) = initialState(3);
sliding = zeros(2,sampleCount);
sliding(:,1) = initialState(2)+Lamda1*initialState(1);
steering = zeros(2,sampleCount);
delta_u = zeros(1,sampleCount);
e1_D = zeros(1,sampleCount);
e1_DD = zeros(1,sampleCount);
OV_D = zeros(1,sampleCount-1);
for k = 1:sampleCount-1
    rsmlcRate = A*state(:,2)+B1*steering(2,k)+B2*yawRate;
    smlcRate = A*state(:,1)+B1*steering(1,k)+B2*yawRate;
    e1_DD(k) = rsmlcRate(2);
    state = state + [smlcRate,rsmlcRate]*dt;
    lateralError(:,k+1) = state(1,:).';
    yawError(:,k+1) = state(3,:).';
    e1_D(k+1) = state(2,2);
    sliding(:,k+1) = (state(2,:)+Lamda1*state(1,:)).';

    sNext = sliding(2,k+1);
    sPrev = sliding(2,k);
    q = (0.5*sNext*sNext-0.5*sPrev*sPrev)/dt;
    OV_D(k) = q;
    if abs(sNext) >= eps_s
        delta_u(k+1) = min(limit_delta_u,max(-limit_delta_u, ...
            (1/sNext)*(aa*q+bb*abs(q))));
    end
    steering(2,k+1) = min(limit_delta_u,max(-limit_delta_u, ...
        steering(2,k)-delta_u(k+1)));

    sNextDo = sliding(1,k+1);
    sPrevDo = sliding(1,k);
    delta_u_Do = 0;
    if abs(sNextDo) >= epsSmlc
        qDo = (0.5*sNextDo*sNextDo-0.5*sPrevDo*sPrevDo)/dt;
        delta_u_Do = (alpha_Do*qDo+beta_Do*abs(qDo))/(b21_nom*sNextDo);
    end
    steering(1,k+1) = min(limit_delta_u,max(-limit_delta_u, ...
        steering(1,k)-delta_u_Do));
end

% Evaluate the residual with the pre-update acceleration and steering.
% This correction preserves the sampled Section 5.1 residual definition.
rsmlcRate = A*state(:,2)+B1*steering(2,end)+B2*yawRate;
e1_DD(end) = rsmlcRate(2);
figure5Data = struct;
figure5Data.t = t_simp(2:end);
figure5Data.s = sliding(2,2:end);
figure5Data.sPrev = sliding(2,1:end-1);
figure5Data.q = OV_D;
figure5Data.G = figure5Data.s .* (e1_DD(2:end)+Lamda1*e1_D(2:end) + ...
    b21.*(steering(2,1:end-1)-steering(2,2:end)));
figure5Data.params = [Vx_1,m,Iz,Lf,Lr,Lamda1,aa,bb];
figure5Data.b = b21;
figure5Data.b0 = .99*b21;
figure5Data.epsS = eps_s;
figure5Data.gateUsesCurrentS = true;
b0 = figure5Data.b0;

sim = struct('t',t_simp,'dt',dt,'duration',duration_sim,'speed',Vx_1, ...
    'radius',radius,'controllerNames',["SMLC";"RSMLC"],'e1',lateralError, ...
    'e2',yawError,'s',sliding,'u',steering,'steeringLimit',limit_delta_u);
sim.saturationLimits = [limit_delta_u;limit_delta_u];
sim.vehicle = struct('m',m,'Iz',Iz,'Lf',Lf,'Lr',Lr,'Cf',Cf,'Cr',Cr);
sim.smlc = struct('lambda',Lamda1,'alpha',alpha_Do,'beta',beta_Do, ...
    'epsS',epsSmlc,'bNominal',b21_nom);
sim.rsmlc = struct('lambda',Lamda1,'eta1',aa,'eta2',bb,'epsS',eps_s, ...
    'delta',delta_u,'b0',b0);
sim.figure5 = figure5Data;

end
