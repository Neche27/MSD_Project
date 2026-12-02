clear;
clc;
close all;

%% Physical parameters

m = 0.2;
wn = 46.11;
k0 = m*wn^2;

%% Initial conditions

x0 = 0.05;
v0 = 0;

X0 = [x0; v0];

tspan = 0:0.001:1;

%% Damping conditions

zeta_values = [0.229, 1, 1.5];

figure;
hold on;

for i = 1:length(zeta_values)

    zeta = zeta_values(i);

    c0 = 2*m*zeta*wn;

    ode = @(t,X) [X(2);
                 -(k0/m)*X(1)-(c0/m)*X(2)];

    [t,X] = ode45(ode,tspan,X0);

    plot(t,X(:,1)*1000,'LineWidth',1.5);

end

%% Graph formatting

xlabel('Time (s)');
ylabel('Displacement (mm)');
title('Comparison of Damping Conditions');

legend('Underdamped','Critically damped',...
       'Overdamped');

grid on;
hold off;