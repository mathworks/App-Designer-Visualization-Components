classdef uisim3d_demo < matlab.apps.AppBase
    % Copyright 2026 The MathWorks, Inc.

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure    matlab.ui.Figure
        GridLayout  matlab.ui.container.GridLayout
        UnrealView  uisim3d
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app)
            try
                world = sim3d.World();

                box = sim3d.Actor(ActorName='BlueBox');
                createShape(box, 'box');
                box.Color = [0.12 0.48 0.90];
                add(world, box);

                sphere = sim3d.Actor(ActorName='OrangeSphere', Translation=[0 2 0]);
                createShape(sphere, 'sphere');
                sphere.Color = [1.00 0.38 0.10];
                add(world, sphere);
                createViewport(world, Translation=[-6 0 2], Rotation=[0 0 0]);

                plot(app.UnrealView, world);
                drawnow;
                run(app.UnrealView);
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
            app.UIFigure.Name = 'uisim3d Custom Component';
            app.UIFigure.Tag = 'uisim3d_demo';

            % Create GridLayout
            app.GridLayout = uigridlayout(app.UIFigure);
            app.GridLayout.ColumnWidth = {'1x'};
            app.GridLayout.RowHeight = {'1x'};

            % Create UnrealView
            app.UnrealView = uisim3d(app.GridLayout);
            app.UnrealView.Layout.Row = 1;
            app.UnrealView.Layout.Column = 1;

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = uisim3d_demo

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
