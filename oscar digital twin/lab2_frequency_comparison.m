
clear;
clc;
close all;

%% Physical parameters - Lab 2 preparation

m = 0.2;
wn0 = 45.36;
zeta0 = 0.145;

k0 = m*wn0^2;
c0 = 2*m*zeta0*wn0;

kc = 40;          % Assumed cable stiffness
k1 = k0 + kc;

%% Lab 2 tested frequencies

f_test = (1:6)';
PWM = 80*ones(size(f_test));

% Experimental values could not be reliably identified

G_exp = NaN(size(f_test));
phase_exp = NaN(size(f_test));

%% Theoretical frequency response

w = 2*pi*f_test;

G = kc./(k1-m*w.^2+1i*c0*w);

G_theory = abs(G);
phase_theory = rad2deg(angle(G));

%% Numerical frequency response

A = 0.01;         % Motor-side amplitude (m)

G_num = zeros(size(f_test));
phase_num = zeros(size(f_test));

options = odeset('RelTol',1e-8,...
                 'AbsTol',1e-10);

for i = 1:length(f_test)

    f = f_test(i);
    omega = 2*pi*f;

    ym = @(t) A*sin(omega*t);

    %% Cart state equations

    ode = @(t,X) [
        X(2);
        (kc*ym(t)-c0*X(2)-k1*X(1))/m
    ];

    %% Simulate 12 cycles

    tspan = linspace(0,12/f,12001);

    [t,X] = ode45(ode,tspan,[0;0],options);

    x = X(:,1);

    %% Select last five cycles

    idx = t >= 7/f;

    ts = t(idx);
    xs = x(idx);

    %% Fit steady-state sinusoidal response

    B = [sin(omega*ts),cos(omega*ts)];

    coefficients = B\xs;

    C = coefficients(1);
    D = coefficients(2);

    %% Extract amplitude and phase

    amplitude = sqrt(C^2+D^2);

    G_num(i) = amplitude/A;

    phase_num(i) = atan2d(D,C);

end

%% Display comparison table

Results = table(f_test,PWM,...
    G_theory,G_num,...
    phase_theory,phase_num,...
    G_exp,phase_exp,...
    'VariableNames',{'Frequency_Hz','PWM_counts',...
    'Theoretical_Gain','Numerical_Gain',...
    'Theoretical_Phase_deg','Numerical_Phase_deg',...
    'Experimental_Gain_mm_per_PWM',...
    'Experimental_Phase_deg'});

disp(Results);

%% Full theoretical frequency response

f_full = linspace(0.1,15,2000);

w_full = 2*pi*f_full;

G_full = kc./(k1-m*w_full.^2+1i*c0*w_full);

%% Magnitude comparison

figure;

subplot(2,1,1);

plot(f_full,abs(G_full),...
    'b','LineWidth',1.5);

hold on;

plot(f_test,G_num,'ro',...
    'MarkerSize',7,'LineWidth',1.5);

xline(1,'k--');
xline(6,'k--');

xlabel('Frequency (Hz)');
ylabel('Magnitude (mm/mm)');

title('Theoretical and Numerical FRF');

legend('Theoretical FRF',...
       'Numerical verification',...
       'Location','best');

grid on;
hold off;

%% Phase comparison

subplot(2,1,2);

plot(f_full,rad2deg(angle(G_full)),...
    'b','LineWidth',1.5);

hold on;

plot(f_test,phase_num,'ro',...
    'MarkerSize',7,'LineWidth',1.5);

xline(1,'k--');
xline(6,'k--');

xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');

legend('Theoretical FRF',...
       'Numerical verification',...
       'Location','best');

grid on;
hold off;

%% Verification errors

gain_error = max(abs(G_theory-G_num));

phase_error = max(abs(phase_theory-phase_num));

fprintf('\nMaximum gain error: %.3e\n',gain_error);

fprintf('Maximum phase error: %.3e degrees\n',...
    phase_error);

%% Experimental limitations

fprintf('\nLab 2 experimental frequency sweep:\n');

fprintf('Tested frequencies: 1-6 Hz\n');

fprintf('Command amplitude: 80 PWM counts\n');

fprintf('Experimental amplitude: Not reliably identifiable\n');

fprintf('Experimental phase: Not reliably identifiable\n');

fprintf('No calibrated PWM-to-displacement FRF available.\n');

%% Export results

writetable(Results,'Lab2_FRF_Comparison.csv');
