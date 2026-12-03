
function out = rc_filter(p)
% OSCAR Digital Twin - Numerical simulation engine
% Standalone operation or callable from the GUI.
% All calculations use SI units internally.

standalone = nargin == 0;

%% DEFAULT PARAMETERS FOR STANDALONE OPERATION

if standalone

    p.m = 0.2;
    p.k0 = p.m*45.36^2;
    p.c = 2*p.m*0.145*45.36;
    p.kc = 40;

    p.x0 = 0.05;
    p.A = 0.01;
    p.f = 4;
    p.T = 2;

    p.Km = 5;
    p.tm = 0.1;
    p.rm = 0.01;
    p.V = 1;

    p.fa = 30;
    p.za = 0.7;

    p.R = 10000;
    p.C = 1e-6;

    p.mode = 'Displacement sine';
    p.motorMode = 'Voltage step';

end

%% DERIVED PARAMETERS

p.k = p.k0+p.kc;

p.wa = 2*pi*p.fa;

p.tau = p.R*p.C;

out = integrateModel(p);

%% STANDALONE DEMONSTRATION

if standalone

    % Compare two RC filter configurations.

    p2 = p;
    p2.C = 10e-6;
    p2.tau = p2.R*p2.C;

    out2 = integrateModel(p2);

    figure('Name','RC Filter Time Response');

    subplot(2,1,1);

    plot(out.t,[out.a out.sensor out.filtered],...
        'LineWidth',1.4);

    xlabel('Time (s)');
    ylabel('Acceleration (m/s^2)');
    title('RC = 0.01 s');

    legend('True acceleration',...
        'Virtual sensor','Filtered');

    grid on;

    subplot(2,1,2);

    plot(out2.t,[out2.a out2.sensor out2.filtered],...
        'LineWidth',1.4);

    xlabel('Time (s)');
    ylabel('Acceleration (m/s^2)');
    title('RC = 0.1 s');

    legend('True acceleration',...
        'Virtual sensor','Filtered');

    grid on;

    %% FREQUENCY RESPONSE COMPARISON

    f = logspace(-1,2,1500)';

    s = 1i*2*pi*f;

    Ha = p.wa^2./...
        (s.^2+2*p.za*p.wa*s+p.wa^2);

    H1 = Ha./(1+p.tau*s);

    H2 = Ha./(1+p2.tau*s);

    H = [ones(size(f)) Ha H1 H2];

    figure('Name','RC Filter Frequency Response');

    subplot(2,1,1);

    semilogx(f,20*log10(abs(H)),...
        'LineWidth',1.4);

    ylabel('Magnitude (dB)');
    title('Sensor and RC Frequency Response');

    legend('True','Sensor only',...
        'Sensor + RC 0.01 s',...
        'Sensor + RC 0.1 s');

    grid on;

    subplot(2,1,2);

    semilogx(f,...
        rad2deg(unwrap(angle(H),[],1)),...
        'LineWidth',1.4);

    xlabel('Frequency (Hz)');
    ylabel('Phase (degrees)');

    grid on;

    fprintf('Filter 1 cutoff: %.3f Hz\n',...
        1/(2*pi*p.tau));

    fprintf('Filter 2 cutoff: %.3f Hz\n',...
        1/(2*pi*p2.tau));

end

end

%% NUMERICAL INTEGRATION FUNCTION

function out = integrateModel(p)

% State vector:
% S(1) = Motor angular velocity
% S(2) = Motor angular position
% S(3) = Cart displacement
% S(4) = Cart velocity
% S(5) = Accelerometer proof mass displacement
% S(6) = Accelerometer proof mass velocity
% S(7) = Filtered acceleration

t = linspace(0,p.T,...
    max(201,ceil(1000*p.T)+1))';

initialX = 0;

if strcmp(p.mode,'Free release')
    initialX = p.x0;
end

initial = [0;0;initialX;0;0;0;0];

options = odeset(...
    'RelTol',1e-7,...
    'AbsTol',1e-9);

%% INTEGRATE COUPLED SYSTEM

[~,S] = ode45(...
    @(t,S) systemODE(t,S,p),...
    t,initial,options);

%% EXTRACT RESULTS

out.t = t;

out.omega = S(:,1);
out.theta = S(:,2);

out.motorY = p.rm*S(:,2);

out.x = S(:,3);
out.v = S(:,4);

out.V = motorVoltage(t,p);

out.ym = motorDisplacement(t,S(:,2),p);

out.a = (p.kc*out.ym...
    -p.c*out.v-p.k*out.x)/p.m;

out.sensor = -p.wa^2*S(:,5);

out.filtered = S(:,7);

out.wn = sqrt(p.k/p.m);

out.zeta = p.c/(2*p.m*out.wn);

out.fc = 1/(2*pi*p.R*p.C);

end

%% COMPLETE DIFFERENTIAL EQUATIONS

function dS = systemODE(t,S,p)

V = motorVoltage(t,p);

ym = motorDisplacement(t,S(2),p);

%% Motor acceleration

motorAcceleration = ...
    (p.Km*V-S(1))/p.tm;

%% True cart acceleration

a = (p.kc*ym-p.c*S(4)-p.k*S(3))/p.m;

%% Accelerometer proof mass

zAcceleration = ...
    -2*p.za*p.wa*S(6)...
    -p.wa^2*S(5)-a;

%% Calibrated accelerometer output

ahat = -p.wa^2*S(5);

%% RC filter

filteredRate = (ahat-S(7))/p.tau;

%% First-order state equations

dS = [
    motorAcceleration;
    S(1);
    S(4);
    a;
    S(6);
    zAcceleration;
    filteredRate
];

end

%% MOTOR VOLTAGE INPUT

function V = motorVoltage(t,p)

if startsWith(p.mode,'Voltage')

    motorMode = p.mode;

else

    motorMode = p.motorMode;

end

if strcmp(motorMode,'Voltage sine')

    V = p.V*sin(2*pi*p.f*t);

else

    V = p.V*ones(size(t));

end

end

%% MOTOR-SIDE DISPLACEMENT

function ym = motorDisplacement(t,theta,p)

switch p.mode

    case 'Free release'

        ym = zeros(size(t));

    case 'Displacement step'

        ym = p.A*ones(size(t));

    case 'Displacement sine'

        ym = p.A*sin(2*pi*p.f*t);

    case {'Voltage step','Voltage sine'}

        ym = p.rm*theta;

    otherwise

        ym = zeros(size(t));

end

end
