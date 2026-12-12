% battery_metrics.m -- run after simulation.  Requires To Workspace blocks (Timeseries format):
%   soc_true, soc_est, V_true, I_cmd      (V_true = noise-free terminal voltage)
battery_params;                      % load parameters (Vref, I_cut ...)
out = sim('battery_modelling_v2');
t  = out.soc_true.Time;
st = out.soc_true.Data(:);  se = out.soc_est.Data(:);
% V_true is logged at variable solver steps, the others at Ts -> resample onto the same time vector t
[tv,iu] = unique(out.V_true.Time);  Vd = out.V_true.Data(:);  V = interp1(tv, Vd(iu), t, 'linear', 'extrap');
[ti,iu] = unique(out.I_cmd.Time);   Id = out.I_cmd.Data(:);   I = interp1(ti, Id(iu), t, 'linear', 'extrap');

% ---- charging controller metrics ----
icv   = find(V >= Vref-0.05, 1);                 % first time terminal V reaches the limit (CC -> CV)
Vpk   = max(V(icv:end));
OS_V  = Vpk - Vref;
fprintf('CC->CV at t = %.3f s\n', t(icv));
fprintf('Voltage overshoot = %.3f V (%.2f %%)\n', OS_V, 100*OS_V/Vref);
tail  = V(t > 0.9*t(end));
fprintf('Steady-state error = %.4f V\n', Vref - mean(tail));
outb  = find(abs(V(icv:end)-Vref) > 0.1, 1, 'last');
if isempty(outb), ts = 0; else, ts = t(icv+outb-1) - t(icv); end
fprintf('Settling time (+/-0.1 V) = %.3f s\n', ts);
ic = find(I < I_cut, 1);
if ~isempty(ic), fprintf('Taper cut-off at t = %.3f s, SOC = %.3f\n', t(ic), st(ic)); end

% ---- estimator metrics ----
e = se - st;
conv = find(abs(e) < 0.02, 1);
fprintf('EKF converged (|err|<0.02) at t = %.3f s\n', t(conv));
m = t > 0.5;
fprintf('EKF error after 0.5 s: max = %.4f, RMS = %.4f\n', max(abs(e(m))), sqrt(mean(e(m).^2)));

% ---- plots ----
figure; 
subplot(4,1,1); plot(t,st,t,se); legend('True SOC','EKF SOC'); grid on; ylabel('SOC');
subplot(4,1,2); plot(t,e); grid on; ylabel('SOC error');
subplot(4,1,3); plot(t,V); yline(Vref,'--'); grid on; ylabel('Terminal V [V]');
subplot(4,1,4); plot(t,I); grid on; ylabel('Charge I [A]'); xlabel('Time [s]');