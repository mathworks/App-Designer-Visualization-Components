classdef uisatelliteviewer_demo < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure           matlab.ui.Figure
        GridLayout         matlab.ui.container.GridLayout
        uisatelliteviewer  uisatelliteviewer
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app)
            try
                t0 = datetime(2026, 12, 24, 12, 0, 0, 'TimeZone', 'UTC');
                sc = satelliteScenario(t0, t0 + hours(2), 60);
                % Keep the scenario in the app's embedded viewer.
                sc.AutoShow = false;
                satellite(sc, 6871000, 0.001, 51.6, 15, 0, 0, 'Name', 'DemoSat');
                groundStation(sc, 42.36, -71.06, 'Name', 'Boston');

                viewer = plot(app.uisatelliteviewer, sc);
                showAll(viewer);
            catch exception
                delete(app);
                rethrow(exception);
            end
        end
    end

    % Component initialization
    methods (Access = private)

        % Create UIFigure and components
        function createComponents(app)

            % Create UIFigure and hide until all components are created
            app.UIFigure = uifigure('Visible', 'off');
            app.UIFigure.Position = [120 100 1000 700];
            app.UIFigure.Name = 'Satellite Orbit and Boston Ground Station';
            app.UIFigure.Tag = 'uisatelliteviewer_demo';

            % Create GridLayout
            app.GridLayout = uigridlayout(app.UIFigure);
            app.GridLayout.ColumnWidth = {'1x'};
            app.GridLayout.RowHeight = {'1x'};

            % Create uisatelliteviewer
            app.uisatelliteviewer = uisatelliteviewer(app.GridLayout);
            app.uisatelliteviewer.Layout.Row = 1;
            app.uisatelliteviewer.Layout.Column = 1;

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = uisatelliteviewer_demo

            % Create UIFigure and components
            createComponents(app)

            % Register the app with App Designer
            registerApp(app, app.UIFigure)

            % Execute the startup function
            runStartupFcn(app, @startupFcn)

            if nargout == 0
                clear app
            end
        end

        % Code that executes before app deletion
        function delete(app)

            % Delete UIFigure when app is deleted
            delete(app.UIFigure)
        end
    end
end