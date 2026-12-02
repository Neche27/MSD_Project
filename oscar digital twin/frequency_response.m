
clear;
clc;
close all;

%% Physical parameters - Lab 2 preparation

m = 0.2;
wn0 = 45.36;
zeta0 = 0.145;

k0 = m*wn0^2;
c0 = 2*m*zeta0*wn0;

kc = 40;           % Assumed cable stiffness

%% Engaged system parameters

k1 = k0 + kc;

wn = sqrt(k1/m);
zeta = c0/(2*m*wn);

fn = wn/(2*pi);

%% Frequency range

f = logspace(-1,2,2000);

w = 2*pi*f;

s = 1i*w;

%% Actual transfer function X/Ym

G = kc./(m*s.^2+c0*s+k1);

%% Normalize the transfer function

G0 = kc/k1;

H = G/G0;

%% Magnitude and phase

G_mag = abs(G);
H_mag = abs(H);

phase = angle(H)*180/pi;

%% Calculate system poles

poles = roots([m c0 k1]);

%% Actual frequency response

figure;

subplot(2,1,1);

semilogx(f,G_mag,'b','LineWidth',1.5);

xlabel('Frequency (Hz)');
ylabel('Magnitude (mm/mm)');
title('Engaged OSCAR - Actual FRF');

grid on;

subplot(2,1,2);

semilogx(f,phase,'b','LineWidth',1.5);

xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');

grid on;

%% Normalized frequency response

figure;

subplot(2,1,1);

semilogx(f,H_mag,'b','LineWidth',1.5);

hold on;
xline(fn,'k--','Natural frequency');

xlabel('Frequency (Hz)');
ylabel('Normalized magnitude');
title('Normalized Second-Order FRF');

grid on;
hold off;

subplot(2,1,2);

semilogx(f,phase,'b','LineWidth',1.5);

hold on;

yline(-90,'r--');
xline(fn,'k--');

xlabel('Frequency (Hz)');
ylabel('Phase (degrees)');

grid on;
hold off;

%% S-plane pole plot

figure;

plot(real(poles),imag(poles),'rx',...
    'MarkerSize',12,'LineWidth',2);

hold on;

xline(0,'k');
yline(0,'k');

xlabel('Real axis (1/s)');
ylabel('Imaginary axis (rad/s)');
title('Engaged OSCAR - S-Plane Poles');

xlim([-60 20]);
ylim([-60 60]);

grid on;
hold off;

%% Display results

fprintf('Natural frequency: %.3f rad/s\n',wn);

fprintf('Natural frequency: %.3f Hz\n',fn);

fprintf('Damping ratio: %.5f\n',zeta);

fprintf('DC gain: %.5f mm/mm\n',G0);

fprintf('\nSystem poles:\n');
disp(poles);

%% Resonant frequency

if zeta < 1/sqrt(2)

    fr = fn*sqrt(1-2*zeta^2);

    fprintf('Resonant frequency: %.3f Hz\n',fr);

else

    fprintf('No resonance peak\n');

end

%% High-frequency magnitude slope

G10 = kc/(m*(1i*2*pi*10*fn)^2 ...
          +c0*(1i*2*pi*10*fn)+k1);

G100 = kc/(m*(1i*2*pi*100*fn)^2 ...
           +c0*(1i*2*pi*100*fn)+k1);

slope = 20*log10(abs(G100)/abs(G10));

fprintf('High-frequency slope: %.2f dB/decade\n',...
    slope);
