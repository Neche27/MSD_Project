
clear;
clc;
close all;

%% Import experimental data

data = readtable('lab2_step_digitized.csv');

%% Lab 2 preparation parameters

m = 0.2;
wn0 = 45.36;
zeta0 = 0.145;

k0 = m*wn0^2;
c0 = 2*m*zeta0*wn0;

kc = 40;             % Previous simulation assumption
k1 = k0 + kc;

wn1 = sqrt(k1/m);
zeta1 = c0/(2*m*wn1);

%% Trial damping ratios

zeta_values = [zeta1, 1, 1.5];

%% Prescribed motor-side displacement

A = 0.01;            % Demonstration input (m)

xss = kc*A/k1;

tspan = 0:0.001:1;

%% Simulate three damping conditions

for i = 1:length(zeta_values)

    c = 2*m*zeta_values(i)*wn1;

    ode = @(t,X) [
        X(2);
        (kc*A-c*X(2)-k1*X(1))/m
    ];

    [t,X] = ode45(ode,tspan,[0;0]);

    % Normalize by theoretical final displacement

    x_sim(:,i) = X(:,1)/xss;

end

%% Experimental trials

PWM = [40,60];

figure;

for j = 1:length(PWM)

    idx = data.pwm_counts == PWM(j);

    t_exp = data.time_s(idx);

    x_exp = data.displacement_scope_units(idx);

    %% Estimate initial and final displacement

    xi = median(x_exp(t_exp >= 1 & t_exp <= 2.8));

    xf = median(x_exp(t_exp >= 4 & t_exp <= 7.3));

    %% Normalize experimental displacement

    x_norm = (x_exp-xi)/(xf-xi);

    % Approximate observed transition at 3 seconds
    % This is not a verified PWM command timestamp

    t_rel = t_exp-3;

    %% Original experimental response

    subplot(2,2,2*j-1);

    plot(t_exp,x_exp,'r','LineWidth',1);

    xlabel('Time (s)');
    ylabel('Displacement (scope units)');

    title(sprintf('Experiment - %d PWM',PWM(j)));

    grid on;

    %% Normalized model comparison

    subplot(2,2,2*j);

    hold on;

    plot(t_rel,x_norm,'r','LineWidth',1.5);

    plot(t,x_sim(:,1),'b','LineWidth',1.5);

    plot(t,x_sim(:,2),'k--','LineWidth',1.5);

    plot(t,x_sim(:,3),'m--','LineWidth',1.5);

    xlabel('Time relative to transition (s)');
    ylabel('Normalized displacement');

    title(sprintf('Comparison - %d PWM',PWM(j)));

    legend('Experiment','Baseline model',...
        'Critical trial','Overdamped trial');

    xlim([-0.1 1]);

    grid on;
    hold off;

    %% Estimate experimental rise time

    % Median smoothing used only for rise-time estimate

    x_smooth = movmedian(x_norm,5);

    i10 = find(t_exp >= 2.8 & ...
        x_smooth >= 0.1,1,'first');

    i90 = find(t_exp >= 2.8 & ...
        x_smooth >= 0.9,1,'first');

    fprintf('\nTrial: %d PWM\n',PWM(j));

    fprintf('Initial position: %.3f scope units\n',xi);

    fprintf('Final position: %.3f scope units\n',xf);

    if ~isempty(i10) && ~isempty(i90)

        rise_time = t_exp(i90)-t_exp(i10);

        fprintf('Approximate rise time: %.3f s\n',...
            rise_time);

    end

    fprintf('Experimental natural frequency: ');
    fprintf('Not reliably identifiable\n');

    fprintf('Experimental damping ratio: ');
    fprintf('Not reliably identifiable\n');

end

%% Display theoretical engaged parameters

fprintf('\nTheoretical engaged model:\n');

fprintf('Natural frequency: %.2f rad/s\n',wn1);

fprintf('Damping ratio: %.3f\n',zeta1);
