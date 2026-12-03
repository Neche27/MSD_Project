
function r = frequency_response(p,selection,f)
% OSCAR Digital Twin - Frequency-domain engine.
% Supports independent operation and GUI operation.

standalone = nargin == 0;

%% DEFAULT PARAMETERS

if standalone

    p.m = 0.2;
    p.k0 = p.m*45.36^2;
    p.c = 2*p.m*0.145*45.36;
    p.kc = 40;

    p.Km = 5;
    p.tm = 0.1;
    p.rm = 0.01;

    p.fa = 30;
    p.za = 0.7;

    p.R = 10000;
    p.C = 1e-6;

    selection = 'Cart normalized';

end

if nargin < 3

    f = logspace(-1,2,2000)';

end

%% DERIVED PARAMETERS

f = f(:);

w = 2*pi*f;
s = 1i*w;

k = p.k0+p.kc;

wa = 2*pi*p.fa;

tau = p.R*p.C;

wn = sqrt(k/p.m);

zeta = p.c/(2*p.m*wn);

%% TRANSFER FUNCTIONS

D = p.m*s.^2+p.c*s+k;

Gcart = p.kc./D;

Hcart = k./D;

Hforce = 1./D;

Hm = p.Km./(1+p.tm*s);

Hposition = p.rm*Hm./s;

Ha = wa^2./...
    (s.^2+2*p.za*wa*s+wa^2);

Hrc = 1./(1+tau*s);

%% PHASE CALCULATIONS

cartPhase = -atan2d(p.c*w,k-p.m*w.^2);

motorPhase = -atand(p.tm*w);

positionPhase = motorPhase-90;

sensorPhase = -atan2d(...
    2*p.za*wa*w,wa^2-w.^2);

rcPhase = -atand(tau*w);

%% SYSTEM POLES

cartPoles = roots([p.m p.c k]);

motorPole = -1/p.tm;

sensorPoles = roots([1 2*p.za*wa wa^2]);

rcPole = -1/tau;

%% SELECT SUBSYSTEM

units = 'dimensionless';

switch selection

    case 'Cart normalized'

        H = Hcart;

        phase = cartPhase;

        poles = cartPoles;

        order = 'Second order: -40 dB/dec, phase toward -180 deg.';

    case 'Cart X/Ym'

        H = Gcart;

        phase = cartPhase;

        poles = cartPoles;

        units = 'mm/mm';

        order = 'Second order: prescribed motor-side displacement.';

    case 'Cart X/F'

        H = Hforce;

        phase = cartPhase;

        poles = cartPoles;

        units = 'm/N';

        order = 'Second order: external force input.';

    case 'Motor speed'

        H = Hm;

        phase = motorPhase;

        poles = motorPole;

        units = 'rad/s/V';

        order = 'First order: -20 dB/dec, phase toward -90 deg.';

    case 'Motor position'

        H = Hposition;

        phase = positionPhase;

        poles = [motorPole;0];

        units = 'm/V';

        order = ['Two poles including an integrator; '...
            '-40 dB/dec at high frequency.'];

    case 'Integrated motor/cart'

        H = Gcart.*Hposition;

        phase = cartPhase+positionPhase;

        poles = [cartPoles;motorPole;0];

        units = 'm/V';

        order = ['Four poles including an integrator; '...
            '-80 dB/dec, phase toward -360 deg.'];

    case 'Accelerometer'

        H = Ha;

        phase = sensorPhase;

        poles = sensorPoles;

        order = 'Second-order virtual accelerometer.';

    case 'RC filter'

        H = Hrc;

        phase = rcPhase;

        poles = rcPole;

        order = 'First order: -20 dB/dec, phase toward -90 deg.';

    case 'Sensor + RC'

        H = Ha.*Hrc;

        phase = sensorPhase+rcPhase;

        poles = [sensorPoles;rcPole];

        order = ['Third order: -60 dB/dec, '...
            'phase toward -270 deg.'];

    otherwise

        error('Unknown frequency-response subsystem.');

end

%% CHECK TRANSFER PATH

if p.kc == 0 && ...
        any(strcmp(selection,...
        {'Cart X/Ym','Integrated motor/cart'}))

    H(:) = NaN;

    phase(:) = NaN;

    poles = [];

    order = 'No motor-to-cart transfer path while disengaged.';

end

%% HANDLE UNDAMPED RESONANCE

invalid = ~isfinite(H) | abs(H)>1e12;

H(invalid) = NaN;

phase(invalid) = NaN;

%% OUTPUT STRUCTURE

r.f = f;

r.w = w;

r.H = H;

r.magnitude = abs(H);

r.dB = 20*log10(max(abs(H),realmin));

r.phase = phase;

r.poles = poles;

r.units = units;

r.order = order;

r.wn = wn;

r.zeta = zeta;

r.fn = wn/(2*pi);

r.wn_est = NaN(size(f));

r.zeta_est = NaN(size(f));

r.valid = false(size(f));

r.sensitive = false(size(f));

%% IDEAL SECOND-ORDER PARAMETER IDENTIFICATION

if strcmp(selection,'Cart normalized')

    M = abs(H);

    phi = angle(H);

    a = cos(phi)./M;

    b = -sin(phi)./M;

    d = 1-a;

    valid = d>0 & isfinite(M) & M>0 & f>0;

    r.wn_est(valid) = w(valid)./sqrt(d(valid));

    r.zeta_est(valid) = b(valid)./...
        (2*sqrt(d(valid)));

    r.valid = valid;

    r.sensitive = valid & d<0.01;

end

%% STANDALONE FIGURES

if standalone

    figure('Name','Actual Cart FRF');

    subplot(2,1,1);

    semilogx(f,abs(Gcart),...
        'LineWidth',1.5);

    ylabel('Magnitude (mm/mm)');

    title('Motor-Side Displacement to Cart');

    grid on;

    subplot(2,1,2);

    semilogx(f,cartPhase,...
        'LineWidth',1.5);

    xlabel('Frequency (Hz)');
    ylabel('Phase (degrees)');

    grid on;

    figure('Name','Normalized Cart FRF');

    subplot(2,1,1);

    semilogx(f,r.magnitude,...
        'LineWidth',1.5);

    xline(r.fn,'k--');

    ylabel('Normalized magnitude');
    title('Normalized Second-Order Cart');

    grid on;

    subplot(2,1,2);

    semilogx(f,r.phase,...
        'LineWidth',1.5);

    xline(r.fn,'k--');

    yline(-90,'r--');

    xlabel('Frequency (Hz)');
    ylabel('Phase (degrees)');

    grid on;

    figure('Name','Cart Poles');

    plot(real(cartPoles),imag(cartPoles),...
        'rx','MarkerSize',12,...
        'LineWidth',2);

    xline(0,'k');
    yline(0,'k');

    xlabel('Real axis (1/s)');
    ylabel('Imaginary axis (rad/s)');

    title('Cart S-Plane Poles');

    grid on;

    fprintf('Natural frequency: %.4f rad/s\n',wn);

    fprintf('Natural frequency: %.4f Hz\n',r.fn);

    fprintf('Damping ratio: %.5f\n',zeta);

    fprintf('DC gain: %.5f mm/mm\n',p.kc/k);

    disp(cartPoles);

    if zeta>0 && zeta<1/sqrt(2)

        fr = r.fn*sqrt(1-2*zeta^2);

        fprintf('Resonant frequency: %.4f Hz\n',fr);

    end

end

end
