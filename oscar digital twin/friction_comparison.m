
clear;
clc;
close all;

%% Physical parameters - Lab 2 preparation

m = 0.2;
wn0 = 45.36;
zeta0 = 0.145;

k0 = m*wn0^2;

c0 = 2*m*zeta0*wn0;

kc = 40;             % Assumed cable stiffness

k1 = k0 + kc;

%% Friction parameters

cb = 0;              % Assumed background damping

% OFF, nominal friction, increased friction

cf_values = [0,c0,3*c0];

labels = {'Friction OFF',...
          'Nominal friction',...
          'Increased friction'};

tspan = 0:0.001:1;

options = odeset('RelTol',1e-8,...
                 'AbsTol',1e-10);

%% Free response - disengaged cart

x0 = 0.05;

figure;
hold on;

for i = 1:length(cf_values)

    cf = cf_values(i);

    ceff = cb+cf;

    ode = @(t,X) [
        X(2);
        (-ceff*X(2)-k0*X(1))/m
    ];

    [t,X] = ode45(ode,tspan,[x0;0],options);

    plot(t,X(:,1)*1000,'LineWidth',1.5);

end

xlabel('Time (s)');
ylabel('Displacement (mm)');
title('Effect of Friction - Free Response');

legend(labels);
grid on;
hold off;

%% Step response - engaged cart

A = 0.01;            % Motor-side displacement (m)

figure;
hold on;

for i = 1:length(cf_values)

    cf = cf_values(i);

    ceff = cb+cf;

    ode = @(t,X) [
        X(2);
        (kc*A-ceff*X(2)-k1*X(1))/m
    ];

    [t,X] = ode45(ode,tspan,[0;0],options);

    plot(t,X(:,1)*1000,'LineWidth',1.5);

end

yline(1000*kc*A/k1,'k:',...
    'Theoretical equilibrium',...
    'HandleVisibility','off');

xlabel('Time (s)');
ylabel('Displacement (mm)');
title('Effect of Friction - Step Response');

legend(labels);
grid on;
hold off;

%% Effect of changing input amplitude

A_values = [0.005,0.01,0.02];

ceff = cb+c0;

figure;

subplot(2,1,1);
hold on;

for i = 1:length(A_values)

    A = A_values(i);

    ode = @(t,X) [
        X(2);
        (kc*A-ceff*X(2)-k1*X(1))/m
    ];

    [t,X] = ode45(ode,tspan,[0;0],options);

    plot(t,X(:,1)*1000,'LineWidth',1.5);

    x_normalized(:,i) = X(:,1)/(kc*A/k1);

end

xlabel('Time (s)');
ylabel('Displacement (mm)');
title('Effect of Motor-Side Input Amplitude');

legend('5 mm','10 mm','20 mm');

grid on;
hold off;

%% Normalized amplitude comparison

subplot(2,1,2);

plot(t,x_normalized,'LineWidth',1.5);

xlabel('Time (s)');
ylabel('Normalized displacement');
title('Normalized Step Responses');

legend('5 mm','10 mm','20 mm');

grid on;

%% Display friction coefficients

fprintf('Friction OFF: %.3f N.s/m\n',...
    cf_values(1));

fprintf('Nominal friction: %.3f N.s/m\n',...
    cf_values(2));

fprintf('Increased friction: %.3f N.s/m\n',...
    cf_values(3));
