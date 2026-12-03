
function OSCAR_Digital_Twin
% MSE 281 - OSCAR V2 Digital Twin
% Central GUI connecting the existing checkpoint models.

folder = fileparts(mfilename('fullpath'));

%% CREATE APPLICATION

fig = uifigure(...
    'Name','OSCAR V2 | Digital Twin',...
    'Position',[50 50 1250 760],...
    'HandleVisibility','off',...
    'Color',[0.96 0.97 0.98]);

fig.WindowState = 'maximized';

root = uigridlayout(fig,[3 2]);

root.ColumnWidth = {305,'1x'};
root.RowHeight = {45,'1x',25};

%% HEADER

header = uilabel(root,...
    'Text','OSCAR V2 | MSE 281 Interactive Digital Twin',...
    'FontSize',23,...
    'FontWeight','bold',...
    'FontColor',[0.12 0.25 0.4]);

header.Layout.Row = 1;
header.Layout.Column = [1 2];

status = uilabel(root,'Text','Ready');

status.Layout.Row = 3;
status.Layout.Column = [1 2];

%% CONTROL PANEL

left = uigridlayout(root,[2 1]);

left.Layout.Row = 2;
left.Layout.Column = 1;

left.RowHeight = {'1x',42};

g = uigridlayout(left,[25 2]);

g.RowHeight = repmat({29},1,25);
g.ColumnWidth = {'1x',110};

g.Scrollable = 'on';

preset = dropdown(g,1,'Lab preset',...
    {'Lab 1 - A2','Lab 2 - preparation','Custom'});

configuration = dropdown(g,2,'Configuration',...
    {'Disengaged','Engaged'});

mode = dropdown(g,3,'Input',...
    {'Free release',...
    'Displacement step',...
    'Displacement sine',...
    'Voltage step',...
    'Voltage sine'});

%% CART PARAMETERS

m = field(g,4,'Mass (kg)',0.2,[0.02 5]);

k = field(g,5,'Spring stiffness (N/m)',...
    0.2*46.11^2,[0.1 10000]);

c = field(g,6,'Damping (Ns/m)',...
    2*0.2*0.229*46.11,[0 100]);

kc = field(g,7,'Cable stiffness (N/m)',40,[0 10000]);

uil = uilabel(g,'Text','Friction');

uil.Layout.Row = 8;
uil.Layout.Column = 1;

friction = uicheckbox(g,...
    'Text','ON','Value',true);

friction.Layout.Row = 8;
friction.Layout.Column = 2;

x0 = field(g,9,'Release (mm)',50,[-500 500]);

A = field(g,10,'Input amplitude (mm)',10,[0 500]);

f = field(g,11,'Frequency (Hz)',4,[0.1 50]);

%% MOTOR PARAMETERS

Km = field(g,12,'Motor gain (rad/s/V)',5,[0.01 100]);

tm = field(g,13,'Motor time constant (s)',0.1,[0.01 5]);

rm = field(g,14,'Pulley radius (mm)',10,[0.1 100]);

V = field(g,15,'Motor voltage (V)',1,[-12 12]);

motorMode = dropdown(g,16,'Motor test input',...
    {'Voltage step','Voltage sine'});

%% SENSOR PARAMETERS

fa = field(g,17,'Sensor frequency (Hz)',30,[0.5 100]);

za = field(g,18,'Sensor damping ratio',0.7,[0 3]);

%% RC PARAMETERS

R = field(g,19,'Resistance (kOhm)',10,[1 100]);

C = field(g,20,'Capacitance (uF)',1,[1 100]);

T = field(g,21,'Duration (s)',2,[0.2 10]);

%% PARAMETER NOTES

note = uilabel(g,...
    'Text',['Added mass is the effective model mass. '...
    'Nominal damping represents equivalent viscous friction. '...
    'Cable, motor and instrument parameters are assumptions.'],...
    'WordWrap','on');

note.Layout.Row = [22 25];
note.Layout.Column = [1 2];

%% RUN BUTTON

runButton = uibutton(left,...
    'Text','INTEGRATE / RUN',...
    'FontWeight','bold',...
    'BackgroundColor',[0.15 0.40 0.70],...
    'FontColor',[1 1 1],...
    'ButtonPushedFcn',@runSimulation);

%% MAIN APPLICATION TABS

tabs = uitabgroup(root);

tabs.Layout.Row = 2;
tabs.Layout.Column = 2;

motionTab = uitab(tabs,'Title','Cart motion');

motorTab = uitab(tabs,'Title','DC motor');

frfTab = uitab(tabs,'Title','FRF and poles');

sensorTab = uitab(tabs,'Title','Sensors and RC');

labTab = uitab(tabs,'Title','Lab data');

checkpointTab = uitab(tabs,'Title','Checkpoint scripts');

%% =====================================================
% CART MOTION TAB
% ======================================================

mg = uigridlayout(motionTab,[5 1]);

mg.RowHeight = {45,'0.8x',35,'1x','1x'};

readout = uilabel(mg,...
    'FontWeight','bold',...
    'WordWrap','on');

animation = uiaxes(mg);

playButton = uibutton(mg,...
    'Text','Play animation',...
    'ButtonPushedFcn',@playAnimation);

axX = uiaxes(mg);

axA = uiaxes(mg);

%% =====================================================
% DC MOTOR TAB
% ======================================================

motg = uigridlayout(motorTab,[5 1]);

motg.RowHeight = {45,'1x','1x','1x','1x'};

motorNote = uilabel(motg,'WordWrap','on');

axV = uiaxes(motg);

axW = uiaxes(motg);

axTheta = uiaxes(motg);

axMotor = uiaxes(motg);

%% =====================================================
% FREQUENCY RESPONSE TAB
% ======================================================

fg = uigridlayout(frfTab,[4 2]);

fg.RowHeight = {40,'1x','1x',90};

fg.ColumnWidth = {'1x','1x'};

fc = uigridlayout(fg,[1 4]);

fc.Layout.Row = 1;
fc.Layout.Column = [1 2];

fc.ColumnWidth = {'1x',85,85,100};

subsystem = uidropdown(fc,...
    'Items',{...
    'Cart normalized',...
    'Cart X/Ym',...
    'Cart X/F',...
    'Motor speed',...
    'Motor position',...
    'Integrated motor/cart',...
    'Accelerometer',...
    'RC filter',...
    'Sensor + RC'});

uilabel(fc,'Text','Selected Hz');

selectedF = uieditfield(fc,'numeric',...
    'Value',4,...
    'Limits',[0.1 100]);

uibutton(fc,...
    'Text','Cart fn',...
    'ButtonPushedFcn',@naturalFrequency);

axMag = uiaxes(fg);

axMag.Layout.Row = 2;
axMag.Layout.Column = 1;

axPhase = uiaxes(fg);

axPhase.Layout.Row = 3;
axPhase.Layout.Column = 1;

axPoles = uiaxes(fg);

axPoles.Layout.Row = [2 3];
axPoles.Layout.Column = 2;

frfReadout = uilabel(fg,...
    'WordWrap','on',...
    'FontSize',12);

frfReadout.Layout.Row = 4;
frfReadout.Layout.Column = [1 2];

%% =====================================================
% SENSOR AND RC TAB
% ======================================================

sg = uigridlayout(sensorTab,[4 2]);

sg.RowHeight = {50,'1x','1x','1x'};

sensorNote = uilabel(sg,'WordWrap','on');

sensorNote.Layout.Row = 1;
sensorNote.Layout.Column = [1 2];

axSensor = uiaxes(sg);

axSensor.Layout.Row = 2;
axSensor.Layout.Column = [1 2];

axFilter = uiaxes(sg);

axFilter.Layout.Row = 3;
axFilter.Layout.Column = [1 2];

axSensorMag = uiaxes(sg);

axSensorMag.Layout.Row = 4;
axSensorMag.Layout.Column = 1;

axSensorPhase = uiaxes(sg);

axSensorPhase.Layout.Row = 4;
axSensorPhase.Layout.Column = 2;

%% =====================================================
% EXPERIMENTAL DATA TAB
% ======================================================

lg = uigridlayout(labTab,[5 1]);

lg.RowHeight = {40,'1x','1x',130,80};

lc = uigridlayout(lg,[1 4]);

lc.ColumnWidth = {'1x',95,90,110};

labChoice = uidropdown(lc,...
    'Items',{...
    'Lab 1 - A2',...
    'Lab 2 - 40 PWM',...
    'Lab 2 - 60 PWM',...
    'Lab 2 - FRF'});

uibutton(lc,...
    'Text','Import CSV',...
    'ButtonPushedFcn',@importLab);

uibutton(lc,...
    'Text','Refresh',...
    'ButtonPushedFcn',@plotLab);

uibutton(lc,...
    'Text','Export results',...
    'ButtonPushedFcn',@exportResults);

axLab = uiaxes(lg);

axLab2 = uiaxes(lg);

labTable = uitable(lg);

labNote = uilabel(lg,'WordWrap','on');

%% =====================================================
% EXISTING CHECKPOINT SCRIPTS TAB
% ======================================================

cg = uigridlayout(checkpointTab,[4 1]);

cg.RowHeight = {50,40,45,'1x'};

uilabel(cg,...
    'Text','Independent Checkpoint Simulations',...
    'FontWeight','bold',...
    'FontSize',18);

scriptChoice = uidropdown(cg,...
    'Items',{...
    'unpowered_oscar.m',...
    'damping_comparison.m',...
    'lab1_validation.m',...
    'lab1_experimental_overlay.m',...
    'integrated_oscar.m',...
    'lab2_step_comparison.m',...
    'frequency_response.m',...
    'frf_identification.m',...
    'lab2_frequency_comparison.m',...
    'friction_comparison.m',...
    'accelerometer.m',...
    'rc_filter.m'});

uibutton(cg,...
    'Text','Run selected checkpoint script',...
    'ButtonPushedFcn',@runCheckpoint);

uilabel(cg,...
    'Text',['Your original simulations remain independently runnable. '...
    'They use their own parameters and generate their own figures. '...
    'The live GUI uses rc_filter.m and frequency_response.m '...
    'as callable numerical engines.'],...
    'WordWrap','on');

%% APPLICATION STATE

p = [];
out = [];

playing = false;
busy = false;
dirty = false;

cartBody = [];
wheel1 = [];
wheel2 = [];

springLine = [];
cableLine = [];

lab1Path = fullfile(folder,...
    'lab1_A2_digitized.csv');

lab2Path = fullfile(folder,...
    'lab2_step_digitized.csv');

frfPath = fullfile(folder,...
    'Lab2_FRF_Comparison.csv');

%% REGISTER CALLBACKS

preset.ValueChangedFcn = @loadPreset;

configuration.ValueChangedFcn = @changeConfiguration;

subsystem.ValueChangedFcn = @plotFRF;

selectedF.ValueChangedFcn = @plotFRF;

labChoice.ValueChangedFcn = @plotLab;

allFields = {m,k,c,kc,friction,x0,A,f,...
    Km,tm,rm,V,motorMode,fa,za,R,C,T,mode};

for j = 1:numel(allFields)

    allFields{j}.ValueChangedFcn = @markDirty;

end

%% AUTOMATIC INITIAL SIMULATION

changeConfiguration([],[]);

runSimulation([],[]);

%% =====================================================
% PARAMETER CALLBACKS
% ======================================================

    function markDirty(~,~)

        dirty = true;

        status.Text = ...
            'Parameters changed. Press INTEGRATE / RUN.';

    end

    function loadPreset(~,~)

        if strcmp(preset.Value,'Custom')
            return;
        end

        m.Value = 0.2;

        kc.Value = 40;

        friction.Value = true;

        x0.Value = 50;

        A.Value = 10;

        f.Value = 4;

        T.Value = 2;

        if strcmp(preset.Value,'Lab 1 - A2')

            k.Value = 0.2*46.11^2;

            c.Value = 2*0.2*0.229*46.11;

            configuration.Value = 'Disengaged';

        else

            k.Value = 0.2*45.36^2;

            c.Value = 2*0.2*0.145*45.36;

            configuration.Value = 'Engaged';

        end

        changeConfiguration([],[]);

    end

    function changeConfiguration(~,~)

        if strcmp(configuration.Value,'Disengaged')

            mode.Items = {'Free release'};

            mode.Value = 'Free release';

        else

            mode.Items = {...
                'Free release',...
                'Displacement step',...
                'Displacement sine',...
                'Voltage step',...
                'Voltage sine'};

            mode.Value = 'Displacement step';

        end

        markDirty([],[]);

    end

%% =====================================================
% MAIN SIMULATION
% ======================================================

    function runSimulation(~,~)

        if busy || playing
            return;
        end

        busy = true;

        runButton.Enable = 'off';

        playButton.Enable = 'off';

        status.Text = 'Integrating numerical models...';

        drawnow;

        try

            %% COLLECT GUI PARAMETERS

            q.m = m.Value;

            q.k0 = k.Value;

            q.c = c.Value*double(friction.Value);

            q.kcSetting = kc.Value;

            q.kc = kc.Value;

            if strcmp(configuration.Value,'Disengaged')

                q.kc = 0;

            end

            q.x0 = x0.Value/1000;

            q.A = A.Value/1000;

            q.f = f.Value;

            q.T = T.Value;

            q.Km = Km.Value;

            q.tm = tm.Value;

            q.rm = rm.Value/1000;

            q.V = V.Value;

            q.motorMode = motorMode.Value;

            q.fa = fa.Value;

            q.za = za.Value;

            q.R = R.Value*1000;

            q.C = C.Value*1e-6;

            q.mode = mode.Value;

            q.configuration = configuration.Value;

            %% CALL EXISTING SIMULATION ENGINE

            newOut = rc_filter(q);

            p = q;

            out = newOut;

            dirty = false;

            %% UPDATE INTERFACE

            readout.Text = sprintf(...
                ['%s | wn = %.3f rad/s | fn = %.3f Hz | '...
                'zeta = %.5f | c = %.3f Ns/m'],...
                p.configuration,out.wn,...
                out.wn/(2*pi),out.zeta,p.c);

            plotMotion();

            plotMotor();

            plotSensors();

            plotFRF([],[]);

            plotLab([],[]);

            setupAnimation();

            status.Text = ...
                'Simulation complete. Showing last integrated parameters.';

        catch ME

            if isvalid(fig)

                uialert(fig,ME.message,'Simulation error');

                status.Text = 'Simulation failed.';

            end

        end

        busy = false;

        if isvalid(fig)

            runButton.Enable = 'on';

            playButton.Enable = 'on';

        end

    end

%% =====================================================
% CART TIME RESPONSE
% ======================================================

    function plotMotion()

        cla(axX);

        plot(axX,out.t,out.x*1000,...
            'LineWidth',1.5);

        if ~strcmp(p.mode,'Free release')

            hold(axX,'on');

            plot(axX,out.t,out.ym*1000,...
                '--','LineWidth',1.2);

            hold(axX,'off');

            legend(axX,...
                'Cart displacement',...
                'Motor-side displacement',...
                'Location','best');

        else

            legend(axX,'off');

        end

        formatAxis(axX,...
            'Cart displacement',...
            'Time (s)','Displacement (mm)');

        plot(axA,out.t,out.a,...
            'LineWidth',1.5);

        formatAxis(axA,...
            'True cart acceleration',...
            'Time (s)','Acceleration (m/s^2)');

    end

%% =====================================================
% DC MOTOR RESPONSE
% ======================================================

    function plotMotor()

        if startsWith(p.mode,'Voltage')

            motorNote.Text = ...
                ['Integrated motor/cart model. '...
                'One-way coupling without cable-load feedback.'];

        else

            motorNote.Text = ...
                ['Independent motor test. '...
                'Motor is not driving the current cart input.'];

        end

        plot(axV,out.t,out.V,...
            'LineWidth',1.4);

        formatAxis(axV,...
            'Motor voltage',...
            'Time (s)','Voltage (V)');

        plot(axW,out.t,out.omega,...
            'LineWidth',1.4);

        formatAxis(axW,...
            'Angular velocity',...
            'Time (s)','Speed (rad/s)');

        plot(axTheta,out.t,out.theta,...
            'LineWidth',1.4);

        formatAxis(axTheta,...
            'Angular position',...
            'Time (s)','Angle (rad)');

        plot(axMotor,out.t,out.motorY*1000,...
            'LineWidth',1.4);

        formatAxis(axMotor,...
            'Pulley displacement',...
            'Time (s)','Displacement (mm)');

    end

%% =====================================================
% SENSOR AND RC RESPONSE
% ======================================================

    function plotSensors()

        sensorNote.Text = sprintf(...
            ['Sensor fn = %.2f Hz | Sensor zeta = %.2f | '...
            'RC = %.4f s | Cutoff = %.3f Hz. '...
            'Virtual instrumentation does not affect cart motion.'],...
            p.fa,p.za,p.R*p.C,out.fc);

        plot(axSensor,out.t,...
            [out.a out.sensor],...
            'LineWidth',1.4);

        legend(axSensor,...
            'True acceleration',...
            'Virtual accelerometer',...
            'Location','best');

        formatAxis(axSensor,...
            'Accelerometer response',...
            'Time (s)','Acceleration (m/s^2)');

        plot(axFilter,out.t,...
            [out.a out.sensor out.filtered],...
            'LineWidth',1.4);

        legend(axFilter,...
            'True','Sensor','Filtered',...
            'Location','best');

        formatAxis(axFilter,...
            'RC filter response',...
            'Time (s)','Acceleration (m/s^2)');

        %% REUSE FREQUENCY ENGINE

        s1 = frequency_response(p,'Accelerometer');

        s2 = frequency_response(p,'RC filter');

        s3 = frequency_response(p,'Sensor + RC');

        ff = s1.f;

        semilogx(axSensorMag,ff,...
            [zeros(size(ff)) s1.dB s2.dB s3.dB],...
            'LineWidth',1.2);

        legend(axSensorMag,...
            'True','Sensor','RC','Sensor + RC',...
            'Location','best');

        formatAxis(axSensorMag,...
            'Instrument magnitude',...
            'Frequency (Hz)','Gain (dB)');

        semilogx(axSensorPhase,ff,...
            [zeros(size(ff)) ...
             s1.phase s2.phase s3.phase],...
            'LineWidth',1.2);

        formatAxis(axSensorPhase,...
            'Instrument phase',...
            'Frequency (Hz)','Phase (degrees)');

    end

%% =====================================================
% FREQUENCY RESPONSE AND IDENTIFICATION
% ======================================================

    function naturalFrequency(~,~)

        if isempty(out)
            return;
        end

        selectedF.Value = min(100,max(0.1,...
            out.wn/(2*pi)));

        plotFRF([],[]);

    end

    function plotFRF(~,~)

        if isempty(p)
            return;
        end

        selection = subsystem.Value;

        %% CALL FREQUENCY ENGINE

        r = frequency_response(p,selection);

        rs = frequency_response(...
            p,selection,selectedF.Value);

        cla(axMag);
        cla(axPhase);
        cla(axPoles);

        if all(isnan(r.magnitude))

            title(axMag,'No available transfer path');

            frfReadout.Text = r.order;

            return;

        end

        %% MAGNITUDE

        semilogx(axMag,r.f,r.dB,...
            'LineWidth',1.5);

        hold(axMag,'on');

        if isfinite(rs.dB)

            semilogx(axMag,rs.f,rs.dB,...
                'ro','MarkerSize',8,...
                'LineWidth',1.5);

        end

        hold(axMag,'off');

        formatAxis(axMag,...
            'FRF magnitude',...
            'Frequency (Hz)','Magnitude (dB)');

        %% PHASE

        semilogx(axPhase,r.f,r.phase,...
            'LineWidth',1.5);

        hold(axPhase,'on');

        if isfinite(rs.phase)

            semilogx(axPhase,rs.f,rs.phase,...
                'ro','MarkerSize',8,...
                'LineWidth',1.5);

        end

        hold(axPhase,'off');

        formatAxis(axPhase,...
            'FRF phase',...
            'Frequency (Hz)','Phase (degrees)');

        %% S-PLANE

        plot(axPoles,...
            real(r.poles),imag(r.poles),...
            'rx','MarkerSize',12,...
            'LineWidth',2);

        xline(axPoles,0,'k:');

        yline(axPoles,0,'k:');

        xr = max([1;abs(real(r.poles(:)))]);

        yr = max([1;abs(imag(r.poles(:)))]);

        xlim(axPoles,[-1.25*xr 0.25*xr]);

        ylim(axPoles,[-1.25*yr 1.25*yr]);

        formatAxis(axPoles,...
            'S-plane poles',...
            'Real axis (1/s)',...
            'Imaginary axis (rad/s)');

        %% IDENTIFIED PARAMETERS

        estimate = ...
            'Ideal cart identification not applicable.';

        if strcmp(selection,'Cart normalized')

            if rs.valid

                estimate = sprintf(...
                    ['Estimated wn = %.4f rad/s | '...
                    'Estimated zeta = %.5f'],...
                    rs.wn_est,rs.zeta_est);

                if rs.sensitive

                    estimate = [estimate...
                        ' | Low-frequency sensitivity.'];

                end

            else

                estimate = ...
                    'Selected-frequency identification invalid.';

            end

        end

        frfReadout.Text = sprintf(...
            ['f = %.3f Hz | w = %.3f rad/s | '...
            'M = %.5g %s | Phase = %.2f deg\n'...
            '%s\n%s'],...
            rs.f,rs.w,rs.magnitude,...
            rs.units,rs.phase,...
            rs.order,estimate);

        if dirty

            frfReadout.Text = [frfReadout.Text ...
                ' | Uses last integrated parameters.'];

        end

    end

%% =====================================================
% CART ANIMATION
% ======================================================

    function setupAnimation()

        cla(animation);

        hold(animation,'on');

        extent = max([60;abs(out.x*1000);...
            abs(out.ym*1000)])+40;

        xlim(animation,[-extent extent]);

        ylim(animation,[0 35]);

        %% TRACK

        plot(animation,...
            [-extent extent],[4 4],...
            'k','LineWidth',2);

        %% CART

        cartBody = rectangle(animation,...
            'Position',[-12 10 24 14],...
            'FaceColor',[0.15 0.45 0.75],...
            'Curvature',0.12);

        %% WHEELS

        wheel1 = rectangle(animation,...
            'Position',[-10 5 6 6],...
            'Curvature',[1 1],...
            'FaceColor',[0.2 0.2 0.2]);

        wheel2 = rectangle(animation,...
            'Position',[4 5 6 6],...
            'Curvature',[1 1],...
            'FaceColor',[0.2 0.2 0.2]);

        %% SPRING AND CABLE

        springLine = plot(animation,...
            nan,nan,'k','LineWidth',1.5);

        cableLine = plot(animation,...
            nan,nan,...
            'Color',[0.85 0.4 0.1],...
            'LineWidth',2);

        text(animation,...
            -extent+10,30,'Spring',...
            'HorizontalAlignment','left');

        if p.kc>0
            text(animation,...
                extent-10,30,'Motor / cable',...
                'HorizontalAlignment','right');
        end

        animation.YTick = [];

        xlabel(animation,...
            'Position (mm) - schematic');

        hold(animation,'off');

        drawFrame(1);

    end

    function drawFrame(i)

        xpos = out.x(i)*1000;

        cartBody.Position = [xpos-12 10 24 14];

        wheel1.Position = [xpos-10 5 6 6];

        wheel2.Position = [xpos+4 5 6 6];

        limits = animation.XLim;

        % Spring on the LEFT side of the cart
        springLine.XData = linspace(...
            limits(1)+5,xpos-12,14);

        springLine.YData = 17+2*...
            [0 0 1 -1 1 -1 1 -1 1 -1 1 -1 0 0];

% Motor / cable on the RIGHT side of the cart
        if p.kc>0

            cableLine.XData = [...
                xpos+12,...
                limits(2)-10+0.25*out.ym(i)*1000];

            cableLine.YData = [17 17];

        else

            cableLine.XData = nan;
            cableLine.YData = nan;

end
        title(animation,sprintf(...
            't = %.3f s | x = %.3f mm | a = %.3f m/s^2',...
            out.t(i),xpos,out.a(i)));

    end

    function playAnimation(~,~)

        if isempty(out) || playing || busy
            return;
        end

        playing = true;

        runButton.Enable = 'off';

        playButton.Enable = 'off';

        n = min(240,max(30,ceil(p.T*60)));

        indices = unique(round(linspace(...
            1,length(out.t),n)));

        for i = indices

            if ~isvalid(fig)
                return;
            end

            drawFrame(i);

            drawnow;

            pause(p.T/max(1,numel(indices)-1));

        end

        playing = false;

        if isvalid(fig)

            runButton.Enable = 'on';

            playButton.Enable = 'on';

        end

    end

%% =====================================================
% LAB DATA COMPARISON
% ======================================================

    function plotLab(~,~)

        if isempty(p)
            return;
        end

        cla(axLab);

        cla(axLab2);

        legend(axLab,'off');

        legend(axLab2,'off');

        title(axLab,'');

        title(axLab2,'');

        labTable.Data = table();

        try

            switch labChoice.Value

                %% LAB 1

                case 'Lab 1 - A2'

                    D = readtable(lab1Path);

                    [t,x] = cleanData(...
                        D.time_s,D.displacement_mm);

                    t = t-t(1);

                    %% REUSE NUMERICAL ENGINE FOR OVERLAY

                    q = p;

                    q.kc = 0;

                    q.mode = 'Free release';

                    q.x0 = x(1)/1000;

                    q.T = t(end);

                    model = rc_filter(q);

                    xp = interp1(model.t,...
                        model.x*1000,t);

                    plot(axLab,t,x,'r',...
                        t,xp,'b--',...
                        'LineWidth',1.4);

                    legend(axLab,...
                        'Digitized experiment',...
                        'Disengaged model',...
                        'Location','best');

                    formatAxis(axLab,...
                        'Lab 1 free response comparison',...
                        'Time (s)','Displacement (mm)');

                    plot(axLab2,t,x-xp,...
                        'LineWidth',1.3);

                    formatAxis(axLab2,...
                        'Model residual',...
                        'Time (s)','Error (mm)');

                    RMSE = sqrt(mean((x-xp).^2));

                    labTable.Data = table(...
                        46.11,0.229,...
                        model.wn,model.zeta,RMSE,...
                        'VariableNames',{...
                        'Lab_wn_rad_s',...
                        'Lab_zeta',...
                        'Model_wn_rad_s',...
                        'Model_zeta',...
                        'RMSE_mm'});

                    labNote.Text = [lab1Path...
                        ' | Approximate digitized A2 data. '...
                        'Model starts at the first measured displacement. '...
                        'Use Lab 1 preset. Calibration trial, '...
                        'not independent experimental validation.'];

                %% LAB 2 STEP RESPONSE

                case {'Lab 2 - 40 PWM','Lab 2 - 60 PWM'}

                    D = readtable(lab2Path);

                    pwm = 40;

                    if strcmp(labChoice.Value,'Lab 2 - 60 PWM')

                        pwm = 60;

                    end

                    D = D(D.pwm_counts==pwm,:);

                    [t,x] = cleanData(...
                        D.time_s,...
                        D.displacement_scope_units);

                    plot(axLab,t,x,'r',...
                        'LineWidth',1.4);

                    formatAxis(axLab,...
                        sprintf('Lab 2 - %d PWM',pwm),...
                        'Time (s)',...
                        'Displacement (scope units)');

                    %% NORMALIZED SHAPE COMPARISON

                    n = max(2,floor(0.15*numel(x)));

                    xi = median(x(1:n));

                    xf = median(x(end-n+1:end));

                    if abs(xf-xi)<1e-9

                        error('No identifiable displacement change.');

                    end

                    xn = (x-xi)/(xf-xi);

                    smoothX = movmedian(xn,5);

                    search = (1:numel(x))'>n;

                    i05 = find(search & smoothX>=0.05,1);

                    if isempty(i05)

                        error('No identifiable transition.');

                    end

                    tAligned = t-t(i05);

                    q = p;

                    q.kc = p.kcSetting;

                    q.mode = 'Displacement step';

                    q.A = 0.01;

                    q.T = 2;

                    if q.kc>0

                        model = rc_filter(q);

                        xss = q.kc*q.A/(q.k0+q.kc);

                        plot(axLab2,...
                            tAligned,xn,'r',...
                            model.t,model.x/xss,'b--',...
                            'LineWidth',1.4);

                        legend(axLab2,...
                            'Normalized experiment',...
                            'Normalized model',...
                            'Location','best');

                    else

                        plot(axLab2,tAligned,xn,'r',...
                            'LineWidth',1.4);

                    end

                    xlim(axLab2,[-0.15 2]);

                    formatAxis(axLab2,...
                        'Normalized step shape comparison',...
                        'Time relative to observed transition (s)',...
                        'Normalized displacement');

                    labTable.Data = table(...
                        pwm,xi,xf,NaN,NaN,...
                        'VariableNames',{...
                        'PWM_counts',...
                        'Initial_scope_units',...
                        'Final_scope_units',...
                        'Experimental_wn',...
                        'Experimental_zeta'});

                    labNote.Text = [lab2Path...
                        ' | Approximate digitized trace. '...
                        'Use Lab 2 preset. Alignment is based on '...
                        'observed motion, not synchronized PWM. '...
                        'Shape comparison only; no calibrated PWM gain. '...
                        'Experimental wn and zeta not reliably identifiable.'];

                %% LAB 2 FREQUENCY RESPONSE

                case 'Lab 2 - FRF'

                    D = readtable(frfPath);

                    plot(axLab,...
                        D.Frequency_Hz,...
                        D.Theoretical_Gain,'b-o',...
                        D.Frequency_Hz,...
                        D.Numerical_Gain,'rx',...
                        'LineWidth',1.4);

                    legend(axLab,...
                        'Theoretical','Numerical',...
                        'Location','best');

                    formatAxis(axLab,...
                        'Saved theoretical/numerical FRF verification',...
                        'Frequency (Hz)','Magnitude (mm/mm)');

                    plot(axLab2,...
                        D.Frequency_Hz,...
                        D.Theoretical_Phase_deg,'b-o',...
                        D.Frequency_Hz,...
                        D.Numerical_Phase_deg,'rx',...
                        'LineWidth',1.4);

                    legend(axLab2,...
                        'Theoretical','Numerical',...
                        'Location','best');

                    formatAxis(axLab2,...
                        'Saved frequency-response phase verification',...
                        'Frequency (Hz)','Phase (degrees)');

                    labTable.Data = D;

                    labNote.Text = [frfPath...
                        ' | Saved Checkpoint 3 verification results. '...
                        'These are simulations, not measured FRFs. '...
                        'Experimental X/U gain and phase could not '...
                        'be reliably determined. NaN means unavailable.'];

            end

            labTable.ColumnName = ...
                labTable.Data.Properties.VariableNames;

        catch ME

            labNote.Text = [...
                'Data comparison unavailable: ' ME.message];

        end

    end

%% =====================================================
% IMPORT DATA
% ======================================================

    function importLab(~,~)

        [file,path] = uigetfile('*.csv',...
            'Select experimental CSV');

        if isequal(file,0)
            return;
        end

        switch labChoice.Value

            case 'Lab 1 - A2'

                lab1Path = fullfile(path,file);

            case {'Lab 2 - 40 PWM','Lab 2 - 60 PWM'}

                lab2Path = fullfile(path,file);

            otherwise

                frfPath = fullfile(path,file);

        end

        plotLab([],[]);

    end

%% =====================================================
% EXPORT RESULTS
% ======================================================

    function exportResults(~,~)

        if isempty(out)
            return;
        end

        destination = uigetdir(folder,...
            'Select export folder');

        if isequal(destination,0)
            return;
        end

        try

            target = fullfile(destination,...
                ['OSCAR_export_' ...
                datestr(now,'yyyymmdd_HHMMSS')]);

            mkdir(target);

            %% TIME RESULTS

            results = table(...
                out.t,...
                out.x*1000,...
                out.v,...
                out.a,...
                out.sensor,...
                out.filtered,...
                out.V,...
                out.omega,...
                out.theta,...
                out.motorY*1000,...
                'VariableNames',{...
                'Time_s',...
                'Displacement_mm',...
                'Velocity_m_s',...
                'True_acceleration_m_s2',...
                'Sensor_acceleration_m_s2',...
                'Filtered_acceleration_m_s2',...
                'Motor_voltage_V',...
                'Motor_speed_rad_s',...
                'Motor_angle_rad',...
                'Pulley_displacement_mm'});

            writetable(results,...
                fullfile(target,'OSCAR_results.csv'));

            %% PARAMETERS

            writetable(...
                struct2table(p,'AsArray',true),...
                fullfile(target,'OSCAR_parameters.csv'));

            %% SELECTED FRF

            r = frequency_response(...
                p,subsystem.Value);

            fr = table(...
                r.f,r.w,r.magnitude,...
                r.dB,r.phase,...
                'VariableNames',{...
                'Frequency_Hz',...
                'Frequency_rad_s',...
                'Magnitude',...
                'Magnitude_dB',...
                'Phase_deg'});

            writetable(fr,...
                fullfile(target,'OSCAR_FRF.csv'));

            %% SELECTED FREQUENCY IDENTIFICATION

            rs = frequency_response(...
                p,subsystem.Value,selectedF.Value);

            selected = table(...
                rs.f,rs.w,rs.magnitude,...
                rs.phase,rs.wn_est,rs.zeta_est,...
                rs.valid,...
                'VariableNames',{...
                'Frequency_Hz',...
                'Frequency_rad_s',...
                'Magnitude',...
                'Phase_deg',...
                'Estimated_wn',...
                'Estimated_zeta',...
                'Identification_valid'});

            writetable(selected,...
                fullfile(target,'Selected_frequency.csv'));

            %% POLES

            poles = table(...
                real(r.poles(:)),imag(r.poles(:)),...
                'VariableNames',{'Real_per_s','Imaginary_rad_s'});

            writetable(poles,...
                fullfile(target,'Poles.csv'));

            %% LAB RESULTS

            if ~isempty(labTable.Data)

                writetable(labTable.Data,...
                    fullfile(target,'Lab_summary.csv'));

            end

            if isfile(lab1Path)

                copyfile(lab1Path,...
                    fullfile(target,'Lab1_source.csv'));

            end

            if isfile(lab2Path)

                copyfile(lab2Path,...
                    fullfile(target,'Lab2_step_source.csv'));

            end

            if isfile(frfPath)

                copyfile(frfPath,...
                    fullfile(target,'Lab2_FRF_source.csv'));

            end

            %% DATA PROVENANCE

            fid = fopen(fullfile(target,...
                'Provenance.txt'),'w');

            if fid>=0

                fprintf(fid,...
                    'Lab 1 source: %s\n',lab1Path);

                fprintf(fid,...
                    'Lab 2 step source: %s\n',lab2Path);

                fprintf(fid,...
                    'Lab 2 FRF source: %s\n',frfPath);

                fprintf(fid,...
                    'Selected FRF: %s\n',subsystem.Value);

                fprintf(fid,...
                    'Magnitude units: %s\n',r.units);

                fprintf(fid,...
                    'Model order: %s\n',r.order);

                fprintf(fid,...
                    ['Digitized experimental data are approximate.\n'...
                    'Effective added mass excludes unloaded cart.\n'...
                    'Cable stiffness is assumed.\n'...
                    'Nominal damping represents equivalent friction.\n'...
                    'Motor and virtual instrument parameters are assumed.\n'...
                    'No calibrated PWM-to-voltage mapping.\n'...
                    'No motor load feedback.\n'...
                    'Experimental Lab 2 FRF not reliably identifiable.\n'...
                    'Exports use last integrated parameters.\n']);

                fclose(fid);

            end

            status.Text = ['Exported to: ' target];

            uialert(fig,...
                ['Results saved to: ' target],...
                'Export complete');

        catch ME

            uialert(fig,ME.message,'Export error');

        end

    end

%% =====================================================
% RUN EXISTING CHECKPOINT SCRIPTS
% ======================================================

    function runCheckpoint(~,~)

        if busy || playing
            return;
        end

        try

            filename = scriptChoice.Value;

            switch filename

                case 'rc_filter.m'

                    rc_filter();

                case 'frequency_response.m'

                    frequency_response();

                otherwise

                    runExistingScript(...
                        fullfile(folder,filename));

            end

            status.Text = ['Executed: ' filename];

        catch ME

            uialert(fig,ME.message,...
                'Checkpoint execution error');

        end

    end

end

%% =====================================================
% HELPER FUNCTIONS
% ======================================================

function h = field(g,row,txt,value,limits)

l = uilabel(g,'Text',txt);

l.Layout.Row = row;

l.Layout.Column = 1;

h = uieditfield(g,'numeric',...
    'Value',value,...
    'Limits',limits);

h.Layout.Row = row;

h.Layout.Column = 2;

end

function h = dropdown(g,row,txt,items)

l = uilabel(g,'Text',txt);

l.Layout.Row = row;

l.Layout.Column = 1;

h = uidropdown(g,'Items',items);

h.Layout.Row = row;

h.Layout.Column = 2;

end

function formatAxis(ax,ttl,xlab,ylab)

title(ax,ttl);

xlabel(ax,xlab);

ylabel(ax,ylab);

grid(ax,'on');

end

function runExistingScript(filename)

% Run standalone script in a separate function workspace.

run(filename);

end

function [t,x] = cleanData(t,x)

t = t(:);

x = x(:);

valid = isfinite(t)&isfinite(x);

t = t(valid);

x = x(valid);

[t,index] = sort(t);

x = x(index);

[t,index] = unique(t,'stable');

x = x(index);

if numel(t)<10

    error('Insufficient valid experimental samples.');

end

end
