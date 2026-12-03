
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

%% Actual model parameters

wn = sqrt(k1/m);
zeta = c0/(2*m*wn);

fn = wn/(2*pi);

%% Selected frequencies for identification

f_selected = [1; 4; 6; fn; 10; 15];

w_selected = 2*pi*f_selected;

s = 1i*w_selected;

%% Calculate normalized frequency response

H = k1./(m*s.^2+c0*s+k1);

M = abs(H);

phi = angle(H);

%% Parameter identification equations

a = cos(phi)./M;

b = -sin(phi)./M;

%% Check validity of identification

valid = (1-a) > 0;

wn_est = NaN(size(a));
zeta_est = NaN(size(a));

wn_est(valid) = w_selected(valid)./...
                sqrt(1-a(valid));

zeta_est(valid) = b(valid)./...
                 (2*sqrt(1-a(valid)));

%% Display identification results

Results = table(f_selected,w_selected,M,...
    rad2deg(phi),wn_est,zeta_est,...
    'VariableNames',{'Frequency_Hz',...
    'Frequency_rad_s','Magnitude',...
    'Phase_deg','Estimated_wn','Estimated_zeta'});

disp(Results);

%% Generate full normalized FRF

f = logspace(-1,2,2000);

w = 2*pi*f;

H_full = k1./(m*(1i*w).^2+c0*(1i*w)+k1);

%% Magnitude plot

figure;

subplot(2,1,1);

semilogx(f,abs(H_full),'b','LineWidth',1.5);

hold on;

semilogx(f_selected,M,'ro',...
    'MarkerSize',7,'LineWidth',1.5);

xlabel('Frequency (Hz)');
ylabel('Normalized magnitude');
title('FRF - Selected Identification Points');

legend('Theoretical FRF','Selected frequencies');

grid on;
hold off;

%% Phase plot

subplot(2,1,2);

semilogx(f,rad2deg(angle(H_full)),...
    'b','LineWidth',1.5);

hold on;

semilogx(f_selected,rad2deg(phi),'ro',...
    'MarkerSize',7,'LineWidth',1.5);

yline(-90,'k--');

xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');

grid on;
hold off;

%% Verification at -90 degree phase

H90 = k1/(m*(1i*wn)^2+c0*(1i*wn)+k1);

M90 = abs(H90);

zeta90 = 1/(2*M90);

fprintf('\nVerification at -90 degrees:\n');

fprintf('Natural frequency: %.5f rad/s\n',wn);

fprintf('Normalized magnitude: %.5f\n',M90);

fprintf('Estimated damping ratio: %.5f\n',zeta90);

%% Compare identified and model parameters

fprintf('\nOriginal model parameters:\n');

fprintf('Natural frequency: %.5f rad/s\n',wn);

fprintf('Damping ratio: %.5f\n',zeta);

fprintf('\nMaximum identification errors:\n');

fprintf('Natural frequency error: %.3e rad/s\n',...
    max(abs(wn_est(valid)-wn)));

fprintf('Damping ratio error: %.3e\n',...
    max(abs(zeta_est(valid)-zeta)));
