clear;
clc;
close all;

%% Import digitized experimental data

data = readtable('lab1_A2_digitized.csv');

t_exp = data.time_s;
x_exp = data.displacement_mm/1000;

%% Lab 1 parameters

m = 0.2;

wn = 46.11;
zeta = 0.229;

k0 = m*wn^2;
c0 = 2*m*zeta*wn;

%% Initial conditions

x0 = x_exp(1);
v0 = 0;

X0 = [x0; v0];

%% State equations

ode = @(t,X) [X(2);
             -(k0/m)*X(1)-(c0/m)*X(2)];

%% Numerical integration

options = odeset('RelTol',1e-8,'AbsTol',1e-10);

[t,X] = ode45(ode,t_exp,X0,options);

x_sim = X(:,1);

%% Experimental and simulated overlay

figure;
hold on;

plot(t_exp,x_exp*1000,'r--','LineWidth',1.5);

plot(t,x_sim*1000,'b','LineWidth',1.5);

xlabel('Time after release (s)');
ylabel('Displacement (mm)');

title('Lab 1 - Experimental vs Simulated Response');

legend('Digitized experimental data',...
       'Simulated response');

grid on;
hold off;

%% Calculate RMSE

RMSE = sqrt(mean((x_exp-x_sim).^2));

fprintf('Initial displacement: %.2f mm\n',x0*1000);
fprintf('RMSE: %.3f mm\n',RMSE*1000);