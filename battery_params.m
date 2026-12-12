% battery_params.m  -- run this BEFORE simulating (or put in Model Properties > Callbacks > InitFcn)
Ts    = 1e-4;           % sample time for noise, EKF, PID
Q_As  = 46;             % capacity [A*s] (time-compressed: 1 s ~ 1 h)
R0    = 0.05;           % ohm
R1    = 0.02;           % ohm
C1    = 1000/3600;      % F  (tau = R1*C1 = 5.56 ms, scaled by same 3600x as capacity)
soc0  = 0.5;            % true initial SOC (integrator initial condition)

% sensor noise (white, sample time = Ts)
var_I = 0.2^2;          % current noise variance  (sigma = 0.2 A)
var_V = 0.1^2;          % voltage noise variance  (sigma = 0.1 V)

% CC-CV charger
Imax  = 40;             % CC current [A]
Vref  = 54.6;           % CV voltage limit [V]
Kp    = 10;             % PI proportional gain  [A/V]
Ki    = 500;            % PI integral gain      [A/(V*s)]
tau_f = 5e-3;           % voltage filter time constant [s]
I_cut = 2.3;            % taper cut-off current (~0.05C) [A]
