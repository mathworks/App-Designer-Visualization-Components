classdef uirfsiteglobe_demo < matlab.apps.AppBase

    % Properties that correspond to app components
    properties (Access = public)
        UIFigure         matlab.ui.Figure
        GridLayout       matlab.ui.container.GridLayout
        BasemapDropDown  matlab.ui.control.DropDown
        BasemapLabel     matlab.ui.control.Label
        uirfsiteglobe    uirfsiteglobe
    end

    % Callbacks that handle component events
    methods (Access = private)

        % Code that executes after component creation
        function startupFcn(app)
            try
                tx = txsite('Name', 'Boston TX', 'Latitude', 42.36, ...
                    'Longitude', -71.06, 'TransmitterFrequency', 900e6, ...
                    'AntennaHeight', 20);
                rx = rxsite('Name', 'Boston RX', 'Latitude', 42.37, ...
                    'Longitude', -71.05);

                % Calculate received power on flat terrain within 3 km of the transmitter.
                pd = coverage(tx, 'freespace', 'Map', 'none', ...
                    'MaxRange', 3000, 'Resolution', 150);
                globe = plot(app.uirfsiteglobe, tx, rx, pd);
                app.BasemapDropDown.Value = globe.Basemap;
                app.BasemapDropDown.Enable = 'on';
            catch exception
                delete(app);
                rethrow(exception);
            end
        end

        % Value changed function: BasemapDropDown
        function BasemapDropDownValueChanged(app, event)
            globe = app.uirfsiteglobe.Globe;
            try
                geobasemap(globe, event.Value);
            catch exception
                app.BasemapDropDown.Value = globe.Basemap;
                uialert(app.UIFigure, exception.message, 'Basemap unavailable');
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
            app.UIFigure.Name = 'Boston RF Coverage';
            app.UIFigure.Tag = 'uirfsiteglobe_demo';

            % Create GridLayout
            app.GridLayout = uigridlayout(app.UIFigure);
            app.GridLayout.ColumnWidth = {'fit', 160, '1x'};
            app.GridLayout.RowHeight = {24, '1x'};

            % Create uirfsiteglobe
            app.uirfsiteglobe = uirfsiteglobe(app.GridLayout);
            app.uirfsiteglobe.Layout.Row = 2;
            app.uirfsiteglobe.Layout.Column = [1 3];

            % Create BasemapLabel
            app.BasemapLabel = uilabel(app.GridLayout);
            app.BasemapLabel.Layout.Row = 1;
            app.BasemapLabel.Layout.Column = 1;
            app.BasemapLabel.Text = 'Basemap';

            % Create BasemapDropDown
            app.BasemapDropDown = uidropdown(app.GridLayout);
            app.BasemapDropDown.Items = {'Dark Water', 'Satellite', 'Streets', 'Topographic', 'Gray Terrain', 'Land Cover'};
            app.BasemapDropDown.ItemsData = {'darkwater', 'satellite', 'streets', 'topographic', 'grayterrain', 'landcover'};
            app.BasemapDropDown.ValueChangedFcn = createCallbackFcn(app, @BasemapDropDownValueChanged, true);
            app.BasemapDropDown.Enable = 'off';
            app.BasemapDropDown.Layout.Row = 1;
            app.BasemapDropDown.Layout.Column = 2;
            app.BasemapDropDown.Value = 'darkwater';

            % Show the figure after all components are created
            app.UIFigure.Visible = 'on';
        end
    end

    % App creation and deletion
    methods (Access = public)

        % Construct app
        function app = uirfsiteglobe_demo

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