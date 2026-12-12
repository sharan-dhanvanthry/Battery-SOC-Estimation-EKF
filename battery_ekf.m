function SOC_est = battery_ekf(I_noisy, V_noisy)
%#codegen
% EKF for a 1st-order Thevenin battery model (48 V pack, time-compressed plant).
% Paste this into the MATLAB Function block.
% Inputs : I_noisy  noisy charge current (A, +ve = charging)
%          V_noisy  noisy terminal voltage (V)
% Output : SOC_est estimated state of charge (0..1)
%
% IMPORTANT: Ts, Q_As, R0, R1, C1 and the OCV table MUST match the Simulink plant
%            (see battery_params.m). Set the block's Sample Time to the same Ts.

    persistent x P
    if isempty(x)
        x = [0.3; 0];             % DELIBERATELY WRONG initial SOC (true = 0.5) -> shows convergence
        P = diag([1e-4, 1e-2]);   % initial covariance (sigma_SOC = 0.01); raise to 0.04 for a "lost" filter
    end

    % ---- model parameters (same as plant) ----
    Ts   = 1e-4;                  % EKF / block sample time [s]
    Q_As = 46;                    % capacity [A*s]  (same as plant gain 1/46)
    R0   = 0.05;                  % series resistance [ohm]
    R1   = 0.02;                  % polarisation resistance [ohm]
    C1   = 1000/3600;             % time-compressed polarisation capacitance [F]  (tau = 5.56 ms)

    % ---- tuning ----
    Qc = diag([1e-9, 1e-7]);      % process noise  [SOC, V1]
    Rc = 1e-2;                    % measurement noise var = (0.1 V)^2  -> match your voltage noise variance

    % ---- OCV table (identical to plant 1-D lookup) ----
    soc_bp   = 0:0.05:1;
    ocv_data = [39.0 39.8 40.6 41.3 42.1 42.9 43.7 44.5 45.2 46.0 46.8 ...
                47.6 48.4 49.1 49.9 50.7 51.5 52.3 53.0 53.8 54.6];

    % ---- 1. PREDICT ----
    a  = exp(-Ts/(R1*C1));
    A  = [1 0; 0 a];
    B  = [Ts/Q_As; R1*(1-a)];
    xp = A*x + B*I_noisy;
    Pp = A*P*A' + Qc;
    xp(1) = min(max(xp(1), 0), 1);

    % ---- 2. OCV value and slope (Jacobian) ----
    idx   = min(max(floor(xp(1)/0.05) + 1, 1), numel(soc_bp)-1);
    slope = (ocv_data(idx+1) - ocv_data(idx)) / 0.05;
    ocv_p = ocv_data(idx) + slope*(xp(1) - soc_bp(idx));
    C     = [slope, 1];

    % ---- 3. UPDATE ----
    V_pred = ocv_p + xp(2) + R0*I_noisy;
    S = C*Pp*C' + Rc;
    K = (Pp*C') / S;
    x = xp + K*(V_noisy - V_pred);
    x(1) = min(max(x(1), 0), 1);
    P = (eye(2) - K*C)*Pp;
    P = (P + P')/2;               % keep P symmetric

    SOC_est = x(1);
end
