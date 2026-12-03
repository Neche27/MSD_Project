
clear;
clc;
close all;

%% Physical cart parameters - Lab 2 preparation

m = 0.2;
wn0 = 45.36;
zeta0 = 0.145;

k0 = m*wn0^2;
c0 = 2*m*zeta0*wn0;

kc = 40;           % Assumed cable stiffness
k1 = k0 + kc;

%% Motor-side sinusoidal input

A = 0.01;          % Input amplitude (m)
f = 4;             % Input frequency (Hz)

ym = @(t) A*sin(2*pi*f*t);

tspan = (0:0.001:2)';

options = odeset('RelTol',1e-8,...
                 'AbsTol',1e-10);

%% Cart state equations

ode_cart = @(t,X) [
    X(2);
    (kc*ym(t)-c0*X(2)-k1*X(1))/m
];

%% Integrate physical cart

cartSol = ode45(ode_cart,[0 2],[0;0],options);

X = deval(cartSol,tspan);

x = X(1,:)';
v = X(2,:)';

%% True cart acceleration

a_cart = @(t) (kc*ym(t) ...
    -c0*deval(cartSol,t,2) ...
    -k1*deval(cartSol,t,1))/m;

a_true = (kc*ym(tspan)-c0*v-k1*x)/m;

%% Virtual accelerometer parameters

fa_values = [30,5,5];          % Hz
zeta_a_values = [0.7,0.7,0.2];

labels = {'30 Hz, zeta = 0.7',...
          '5 Hz, zeta = 0.7',...
          '5 Hz, zeta = 0.2'};

a_sensor = zeros(length(tspan),3);

%% Integrate each accelerometer model

for i = 1:length(fa_values)

    wa = 2*pi*fa_values(i);
    za = zeta_a_values(i);

    ode_sensor = @(t,Z) [
        Z(2);
        -2*za*wa*Z(2)-wa^2*Z(1)-a_cart(t)
    ];

    [t,Z] = ode45(ode_sensor,...
        tspan,[0;0],options);

    %% Calibrated sensor acceleration

    a_sensor(:,i) = -wa^2*Z(:,1);

end

%% Acceleration comparison

figure;

for i = 1:length(fa_values)

    subplot(3,1,i);

    plot(tspan,a_true,'k',...
        'LineWidth',1.5);

    hold on;

    plot(tspan,a_sensor(:,i),'b--',...
        'LineWidth',1.5);

    title(labels{i});
    ylabel('Acceleration (m/s^2)');

    legend('True acceleration',...
           'Virtual accelerometer');

    grid on;
    hold off;

end

xlabel('Time (s)');

sgtitle('Virtual Accelerometer - Time Response');

%% Accelerometer frequency response

f_range = logspace(-1,2,2000);

w = 2*pi*f_range;
s = 1i*w;

figure;

for i = 1:length(fa_values)

    wa = 2*pi*fa_values(i);
    za = zeta_a_values(i);

    H = wa^2./(s.^2+2*za*wa*s+wa^2);

    subplot(2,1,1);

    hold on;

    semilogx(f_range,20*log10(abs(H)),...
        'LineWidth',1.5);

    subplot(2,1,2);

    hold on;

    semilogx(f_range,rad2deg(angle(H)),...
        'LineWidth',1.5);

end

subplot(2,1,1);

set(gca,'XScale','log');
ylabel('Magnitude (dB)');
title('Virtual Accelerometer - FRF');

legend(labels,'Location','best');
grid on;

subplot(2,1,2);

set(gca,'XScale','log');
xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');

legend(labels,'Location','best');
grid on;

%% Calculate acceleration measurement errors

fprintf('Virtual accelerometer comparison:\n');

for i = 1:length(fa_values)

    RMSE = sqrt(mean(...
        (a_sensor(:,i)-a_true).^2));

    fprintf('%s: RMSE = %.4f m/s^2\n',...
        labels{i},RMSE);

end
