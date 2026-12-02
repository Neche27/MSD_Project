clear;
clc;
close all;

%% Lab 1 experimental data - Trial A2

m = 0.2;

x1 = 13.021/1000;
x2 = 2.961/1000;

t1 = 1.865;
t2 = 2.005;

x0 = 0.05;
v0 = 0;

%% Experimental parameter identification

Td = t2-t1;

delta = log(x1/x2);

zeta = delta/sqrt(4*pi^2+delta^2);

wd = 2*pi/Td;

wn = wd/sqrt(1-zeta^2);

k0 = m*wn^2;

c0 = 2*m*zeta*wn;

%% Display calculated parameters

fprintf('Damped period: %.3f s\n',Td);
fprintf('Logarithmic decrement: %.3f\n',delta);
fprintf('Damping ratio: %.3f\n',zeta);
fprintf('Damped frequency: %.2f rad/s\n',wd);
fprintf('Natural frequency: %.2f rad/s\n',wn);
fprintf('Spring stiffness: %.2f N/m\n',k0);
fprintf('Damping coefficient: %.2f N.s/m\n',c0);

%% State equations

ode = @(t,X) [X(2);
             -(k0/m)*X(1)-(c0/m)*X(2)];

options = odeset('RelTol',1e-8,'AbsTol',1e-10);

%% Simulation from release

[t,X] = ode45(ode,0:0.001:1,[x0;v0],options);

%% Plot simulated free response

figure;

plot(t,X(:,1)*1000,'b','LineWidth',1.5);

xlabel('Time after release (s)');
ylabel('Displacement (mm)');
title('Lab 1 - Simulated Free Response');

grid on;

%% Compare measured peaks

% Set the first measured peak as the time reference

t_exp = [0; Td];
x_exp = [x1; x2];

% Simulate from the first measured peak

[t_peak,X_peak] = ode45(ode,0:0.001:0.5,...
                       [x1;0],options);

figure;
hold on;

plot(t_peak,X_peak(:,1)*1000,...
     'b','LineWidth',1.5);

plot(t_exp,x_exp*1000,...
     'ro','MarkerSize',8,'LineWidth',2);

xlabel('Time after first measured peak (s)');
ylabel('Displacement (mm)');

title('Lab 1 - Measured Peak Comparison');

legend('Simulated response','Experimental peaks');

grid on;
hold off;

%% Independent analytical verification

x_exact = exp(-zeta*wn*t).*(...
          x0*cos(wd*t) + ...
          ((v0+zeta*wn*x0)/wd)*sin(wd*t));

max_error = max(abs(X(:,1)-x_exact));

fprintf('Maximum numerical error: %.3e m\n',...
        max_error);