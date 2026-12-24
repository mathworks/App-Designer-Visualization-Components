classdef uisatelliteviewer < matlab.ui.componentcontainer.ComponentContainer
    %UISATELLITEVIEWER Embed a satelliteScenarioViewer in an app panel.
    %   viewer = plot(component, scenario) opens the native scenario viewer in this panel.
    %   close(component) releases the viewer. The caller retains the scenario.

    properties (Access = private, Transient, NonCopyable)
        ViewPanel matlab.ui.container.Panel
    end

    properties (SetAccess = private, Transient, NonCopyable)
        Viewer = []
        Scenario = []
    end

    properties (Access = private, Transient, NonCopyable)
        ViewerHost matlab.ui.container.Panel
        Preview matlab.ui.container.GridLayout
    end

    methods
        function viewer = plot(comp, scenario)
            %PLOT Attach a satellite scenario to the embedded viewer.
            if ~isa(scenario, 'satelliteScenario') || ~isscalar(scenario) || ~isvalid(scenario)
                error('uisatelliteviewer:InvalidScenario', ...
                    'Provide a valid scalar satelliteScenario object.');
            end
            if ~isempty(comp.Viewer) && isvalid(comp.Viewer) && isequal(comp.Scenario, scenario)
                viewer = comp.Viewer;
                return
            end

            host = uipanel(comp.ViewPanel, 'BorderType', 'none', ...
                'Units', 'normalized', 'Position', [0 0 1 1]);
            try
                viewer = satelliteScenarioViewer(scenario, 'Parent', host, 'Basemap', 'darkwater');
            catch exception
                delete(host);
                rethrow(exception);
            end
            close(comp);
            comp.ViewerHost = host;
            comp.Viewer = viewer;
            comp.Scenario = scenario;
            comp.Preview.Visible = 'off';
        end

        function close(comp)
            %CLOSE Release this component's viewer and restore its preview.
            if ~isempty(comp.Viewer) && isvalid(comp.Viewer)
                delete(comp.Viewer);
            end
            comp.Viewer = [];
            comp.Scenario = [];
            if ~isempty(comp.ViewerHost) && isvalid(comp.ViewerHost)
                delete(comp.ViewerHost);
            end
            if ~isempty(comp.Preview) && isvalid(comp.Preview)
                comp.Preview.Visible = 'on';
            end
        end

        function delete(comp)
            for index = 1:numel(comp)
                close(comp(index));
            end
        end
    end

    methods (Access = private)
        function postSetupFcn(comp)
            comp.Preview = uigridlayout(comp.ViewPanel, [1 1]);
            uilabel(comp.Preview, 'Text', 'Attach a satelliteScenario from an app callback to display satellites and ground stations.', ...
                'HorizontalAlignment', 'center', 'WordWrap', 'on');
        end
    end

    methods (Access = protected)
        function update(comp)
            comp.ViewPanel.Position = [1 1 max(1, comp.Position(3)) max(1, comp.Position(4))];
            comp.ViewPanel.BackgroundColor = comp.BackgroundColor;
            comp.Preview.BackgroundColor = comp.BackgroundColor;
        end

        function setup(comp)
            comp.Position = [1 1 320 240];
            comp.ViewPanel = uipanel(comp);
            comp.ViewPanel.AutoResizeChildren = 'off';
            comp.ViewPanel.BorderType = 'none';
            comp.ViewPanel.Title = 'Satellite Scenario';
            comp.ViewPanel.Position = [1 1 320 240];
            postSetupFcn(comp);
        end
    end
end
