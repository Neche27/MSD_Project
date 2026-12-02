
function OSCAR_Digital_Twin

%% Create application window

fig = uifigure('Name','OSCAR V2 - Digital Twin',...
    'Position',[100 100 1100 700]);

main = uigridlayout(fig,[1 2]);
main.ColumnWidth = {290,'1x'};

%% Control panel

panel = uipanel(main,'Title','System Parameters');

controls = uigridlayout(panel,[12 2]);

controls.ColumnWidth = {'1x','1x'};
controls.RowHeight = {30,30,30,30,30,30,...
                      30,30,30,35,60,'1x'};

%% Configuration

uilabel(controls,'Text','Configuration');

configuration = uidropdown(controls,...
    'Items',{'Disengaged','Engaged'},...
    'ValueChangedFcn',@changeConfiguration);

%% Input selection

uilabel(controls,'Text','Input');

inputType = uidropdown(controls,...
    'Items',{'Free'},...
    'Value','Free');

%% Physical parameters

uilabel(controls,'Text','Mass (kg)');
mass = uieditfield(controls,'numeric',...
    'Value',0.2,'Limits',[0.001 Inf]);

uilabel(controls,'Text','Stiffness (N/m)');
stiffness = uieditfield(controls,'numeric',...
    'Value',0.2*46.11^2,'Limits',[0.001 Inf]);

uilabel(controls,'Text','Damping (Ns/m)');
damping = uieditfield(controls,'numeric',...
    'Value',2*0.2*0.229*46.11,...
    'Limits',[0 Inf]);

uilabel(controls,'Text','Cable stiffness (N/m)');
cable = uieditfield(controls,'numeric',...
    'Value',40,'Limits',[0 Inf]);

uilabel(controls,'Text','Free release (mm)');
release = uieditfield(controls,'numeric',...
    'Value',50);

uilabel(controls,'Text','Motor amplitude (mm)');
amplitude = uieditfield(controls,'numeric',...
    'Value',10);

uilabel(controls,'Text','Frequency (Hz)');
frequency = uieditfield(controls,'numeric',...
    'Value',4,'Limits',[0.1 50]);

%% Run button

runButton = uibutton(controls,'push',...
    'Text','Run Simulation',...
    'ButtonPushedFcn',@runSimulation);

runButton.Layout.Column = [1 2];

%% Parameter display

results = uilabel(controls,...
    'Text','Press Run Simulation',...
    'WordWrap','on');

results.Layout.Column = [1 2];

%% Graph and animation panel

graphs = uigridlayout(main,[3 1]);
graphs.RowHeight = {'0.7x','1x','1x'};

animationAxes = uiaxes(graphs);
title(animationAxes,'OSCAR Cart Animation');

displacementAxes = uiaxes(graphs);
title(displacementAxes,'Cart Displacement');

accelerationAxes = uiaxes(graphs);
title(accelerationAxes,'Cart Acceleration');

%% Configuration callback

    function changeConfiguration(~,~)

        if strcmp(configuration.Value,'Disengaged')

            mass.Value = 0.2;
            stiffness.Value = 0.2*46.11^2;
            damping.Value = 2*0.2*0.229*46.11;

            inputType.Items = {'Free'};
            inputType.Value = 'Free';

        else

            mass.Value = 0.2;
            stiffness.Value = 0.2*45.36^2;
            damping.Value = 2*0.2*0.145*45.36;

            inputType.Items = ...
                {'Free','Step','Sinusoidal'};

            inputType.Value = 'Step';

        end

    end

%% Main simulation callback

    function runSimulation(~,~)

        %% Read user parameters

        m = mass.Value;
        k0 = stiffness.Value;
        c0 = damping.Value;

        A = amplitude.Value/1000;
        f = frequency.Value;

        if strcmp(configuration.Value,'Engaged')
            kc = cable.Value;
        else
            kc = 0;
        end

        k = k0+kc;

        %% Select input

        switch inputType.Value

            case 'Free'

                ym = @(t) zeros(size(t));
                x0 = release.Value/1000;

            case 'Step'

                ym = @(t) A*ones(size(t));
                x0 = 0;

            case 'Sinusoidal'

                ym = @(t) A*sin(2*pi*f*t);
                x0 = 0;

        end

        %% State equations

        ode = @(t,X) [
            X(2);
            (kc*ym(t)-c0*X(2)-k*X(1))/m
        ];

        %% Numerical integration

        tspan = 0:0.001:2;

        options = odeset('RelTol',1e-8,...
                         'AbsTol',1e-10);

        [t,X] = ode45(ode,tspan,[x0;0],options);

        x = X(:,1);
        v = X(:,2);

        a = (kc*ym(t)-c0*v-k*x)/m;

        %% Calculate system parameters

        wn = sqrt(k/m);
        zeta = c0/(2*m*wn);

        results.Text = sprintf(...
            'Natural frequency: %.2f rad/s\nDamping ratio: %.3f',...
            wn,zeta);

        %% Displacement graph

        cla(displacementAxes);

        plot(displacementAxes,t,x*1000,...
            'b','LineWidth',1.5);

        title(displacementAxes,'Cart Displacement');
        xlabel(displacementAxes,'Time (s)');
        ylabel(displacementAxes,'Displacement (mm)');

        grid(displacementAxes,'on');

        %% Acceleration graph

        cla(accelerationAxes);

        plot(accelerationAxes,t,a,...
            'r','LineWidth',1.5);

        title(accelerationAxes,'Cart Acceleration');
        xlabel(accelerationAxes,'Time (s)');
        ylabel(accelerationAxes,'Acceleration (m/s^2)');

        grid(accelerationAxes,'on');

        %% Prepare cart animation

        cla(animationAxes);
        hold(animationAxes,'on');

        travel = max(60,max(abs(x*1000))+25);

        xlim(animationAxes,[-travel travel]);
        ylim(animationAxes,[0 35]);

        plot(animationAxes,[-travel travel],[5 5],...
            'k','LineWidth',2);

        cart = rectangle(animationAxes,...
            'Position',[x(1)*1000-15,8,30,15],...
            'FaceColor',[0.2 0.5 0.8],...
            'EdgeColor','k');

        xlabel(animationAxes,'Position (mm)');
        title(animationAxes,'OSCAR Cart Animation');

        animationAxes.YTick = [];

        %% Animate cart

        runButton.Enable = 'off';

        for i = 1:20:length(t)

            if ~isvalid(fig)
                return;
            end

            cart.Position = [x(i)*1000-15,8,30,15];

            title(animationAxes,sprintf(...
                'Time: %.2f s | Position: %.2f mm',...
                t(i),x(i)*1000));

            drawnow;
            pause(0.02);

        end

        hold(animationAxes,'off');

        runButton.Enable = 'on';

    end

end
