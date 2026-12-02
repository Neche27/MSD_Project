
clear;
clc;
close all;

%% Cart parameters - Lab 2 preparation

m = 0.2;
wn0 = 45.36;
zeta0 = 0.145;

k0 = m*wn0^2;
c0 = 2*m*zeta0*wn0;

kc = 40;

%% Motor parameters (assumed)

tau_m = 0.1;
Km = 5;
rm = 0.01;

%% Voltage input

V0 = 1;

V = @(t) V0;

%% Initial conditions

% X1 = Motor angular velocity
% X2 = Motor angular position
% X3 = Cart displacement
% X4 = Cart velocity

X0 = [0; 0; 0; 0];

tspan = 0:0.001:1;

%% Combined state equations

ode = @(t,X) [
    (Km*V(t)-X(1))/tau_m;
    X(1);
    X(4);
    (kc*rm*X(2)-c0*X(4)-(k0+kc)*X(3))/m
];

%% Numerical integration

options = odeset('RelTol',1e-8,'AbsTol',1e-10);

[t,X] = ode45(ode,tspan,X0,options);

%% Extract results

omega_m = X(:,1);
theta_m = X(:,2);

x = X(:,3);
v = X(:,4);

ym = rm*theta_m;

a = (kc*ym-c0*v-(k0+kc)*x)/m;

%% Plot results

figure;

subplot(4,1,1);

plot(t,omega_m,'LineWidth',1.5);
ylabel('Speed (rad/s)');
title('Integrated Motor and Cart Model');
grid on;

subplot(4,1,2);

plot(t,ym*1000,'r--','LineWidth',1.5);
ylabel('Motor position (mm)');
grid on;

subplot(4,1,3);

plot(t,x*1000,'b','LineWidth',1.5);
ylabel('Cart position (mm)');
grid on;

subplot(4,1,4);

plot(t,a,'LineWidth',1.5);
ylabel('Acceleration (m/s^2)');
xlabel('Time (s)');
grid on;

%% Compare motor and cart displacement

figure;

hold on;

plot(t,ym*1000,'r--','LineWidth',1.5);
plot(t,x*1000,'b','LineWidth',1.5);

xlabel('Time (s)');
ylabel('Displacement (mm)');
title('Motor and Cart Displacement Comparison');

legend('Motor-side displacement','Cart displacement');

grid on;
hold off;

%% Display results

fprintf('Final motor speed: %.3f rad/s\n',...
    omega_m(end));

fprintf('Final motor displacement: %.3f mm\n',...
    ym(end)*1000);

fprintf('Final cart displacement: %.3f mm\n',...
    x(end)*1000);
