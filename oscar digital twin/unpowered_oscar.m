
clear;
clc;
close all;

%% Physical parameters - Lab 1 Trial A2

m = 0.2;             % Modelled mass (kg)
wn = 46.11;          % Natural frequency (rad/s)
zeta = 0.229;        % Damping ratio

k0 = m*wn^2;         % Spring stiffness (N/m)
c0 = 2*m*zeta*wn;    % Damping coefficient (N.s/m)

%% Initial conditions

x0 = 0.05;           % Initial displacement (m)
v0 = 0;              % Initial velocity (m/s)

X0 = [x0; v0];

%% Simulation time

tspan = [0 2];

%% State equations

ode = @(t,X) [X(2);
             -(k0/m)*X(1) - (c0/m)*X(2)];

%% Numerical integration

[t,X] = ode45(ode,tspan,X0);

%% Extract results

x = X(:,1);
v = X(:,2);

a = -(k0/m)*x - (c0/m)*v;

%% Plot displacement

figure;

plot(t,x*1000,'b','LineWidth',1.5);

xlabel('Time (s)');
ylabel('Displacement (mm)');
title('Unpowered OSCAR - Free Response');

grid on;

%% Display system parameters

fprintf('Spring stiffness: %.2f N/m\n',k0);
fprintf('Damping coefficient: %.2f N.s/m\n',c0);
fprintf('Natural frequency: %.2f rad/s\n',wn);
fprintf('Damping ratio: %.3f\n',zeta);
