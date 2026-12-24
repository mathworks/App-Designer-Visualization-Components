classdef uirfsiteglobe < matlab.ui.componentcontainer.ComponentContainer
    %UIRFSITEGLOBE Display geographic RF sites and calculated coverage in an embedded globe.
    %   globe = plot(component, tx, rx, data) displays sites and propagationData.
    %   Pass [] for an unused site type. Omit data for a sites-only plot.

    properties (Access = private, Transient, NonCopyable)
        ViewPanel matlab.ui.container.Panel
    end

    properties (SetAccess = private, Transient, NonCopyable)
        Globe = []
    end

    properties (Access = private, Transient, NonCopyable)
        GlobeHost matlab.ui.container.Panel
        Preview matlab.ui.container.GridLayout
    end

    methods
        function globe = plot(comp, tx, rx, data)
            %PLOT Show sites and optional geolocated propagation samples.
            if nargin < 3
                rx = [];
            end
            if nargin < 4
                data = [];
            end
            uirfsiteglobe.validateSites(tx, 'txsite');
            uirfsiteglobe.validateSites(rx, 'rxsite');
            if isempty(tx) && isempty(rx) && isempty(data)
                error('uirfsiteglobe:EmptyPlot', 'Supply at least one site or a coverage dataset.');
            end
            if ~isempty(data) && ~(isa(data, 'propagationData') && isscalar(data))
                error('uirfsiteglobe:InvalidCoverage', 'Pass the propagationData returned by coverage.');
            end

            % Render into a new panel so a failed update preserves the previous plot.
            host = uipanel(comp.ViewPanel, 'BorderType', 'none', ...
                'Units', 'normalized', 'Position', [0 0 1 1]);
            try
                layout = uigridlayout(host, [3 1], 'Padding', [0 0 0 0], 'RowSpacing', 0);
                layout.RowHeight = {'1x', 22, 0};
                mapPanel = uipanel(layout, 'BorderType', 'none');
                globe = geoglobe(mapPanel, 'Basemap', 'darkwater', 'Terrain', 'none');
                hold(globe, 'on');
                key = uigridlayout(layout, [1 3], 'Padding', [4 0 4 0]);
                key.ColumnWidth = {'fit', 'fit', '1x'};

                if ~isempty(data)
                    uirfsiteglobe.plotCoverage(globe, layout, key, data);
                end
                uirfsiteglobe.plotSites(globe, key, tx, 1, 'TX', [0.86 0.30 0.10]);
                uirfsiteglobe.plotSites(globe, key, rx, 2, 'RX', [0.22 0.55 0.95]);
                campos(globe, 'auto');
            catch exception
                delete(host);
                rethrow(exception);
            end
            close(comp);
            comp.GlobeHost = host;
            comp.Globe = globe;
            comp.Preview.Visible = 'off';
        end

        function close(comp)
            %CLOSE Clear the data display and restore the design preview.
            if ~isempty(comp.GlobeHost) && isvalid(comp.GlobeHost)
                delete(comp.GlobeHost);
            end
            comp.Globe = [];
            if ~isempty(comp.Preview) && isvalid(comp.Preview)
                comp.Preview.Visible = 'on';
            end
        end
    end

    methods (Static, Access = private)
        function validateSites(sites, expectedClass)
            if isempty(sites)
                return
            end
            if ~isa(sites, expectedClass) || ~all(strcmp({sites.CoordinateSystem}, 'geographic'))
                error('uirfsiteglobe:InvalidSites', ...
                    'Supply geographic %s objects or [].', expectedClass);
            end
        end

        function plotSites(globe, key, sites, column, label, color)
            if isempty(sites)
                return
            end
            geoplot3(globe, [sites.Latitude], [sites.Longitude], [sites.AntennaHeight], ...
                'LineStyle', 'none', 'Marker', 'o', 'MarkerSize', 11, ...
                'MarkerFaceColor', color, 'MarkerEdgeColor', 'white', 'HeightReference', 'terrain');
            item = uilabel(key, 'Text', label, 'FontColor', color, 'FontWeight', 'bold');
            item.Layout.Row = 1;
            item.Layout.Column = column;
        end

        function plotCoverage(globe, layout, key, data)
            [values, lat, lon] = getDataVariable(data);
            valid = isfinite(values) & isfinite(lat) & isfinite(lon);
            if ~any(valid)
                error('uirfsiteglobe:EmptyCoverage', 'Coverage contains no finite geolocated samples.');
            end
            values = values(valid);
            lat = lat(valid);
            lon = lon(valid);
            limits = [min(values), max(values)];
            if limits(1) == limits(2)
                bins = ones(size(values));
                levels = limits(1);
            else
                edges = linspace(limits(1), limits(2), 6);
                levels = edges(1:end-1);
                bins = discretize(values, edges);
            end
            colors = parula(numel(levels));
            layout.RowHeight{3} = 20;
            scale = uigridlayout(layout, [1 numel(levels)], ...
                'Padding', [0 0 0 0], 'ColumnSpacing', 0);
            scale.Layout.Row = 3;
            for index = 1:numel(levels)
                selected = bins == index;
                color = colors(index,:);
                if any(selected)
                    geoplot3(globe, lat(selected), lon(selected), zeros(nnz(selected),1), ...
                        'HeightReference', 'terrain', 'LineStyle', 'none', 'Marker', 'o', ...
                        'MarkerSize', 5, 'MarkerFaceColor', color, 'MarkerEdgeColor', color);
                end
                ink = double(dot(color, [0.299 0.587 0.114]) < 0.5) * [1 1 1];
                uilabel(scale, 'Text', sprintf('%.3g', levels(index)), ...
                    'HorizontalAlignment', 'center', 'BackgroundColor', color, 'FontColor', ink);
            end
            name = string(data.DataVariableName);
            units = data.Data.Properties.VariableUnits;
            position = strcmp(data.Data.Properties.VariableNames, name);
            if ~isempty(units) && strlength(string(units(position))) > 0
                name = name + " (" + string(units(position)) + ")";
            elseif name == "Power"
                name = "Power (dBm)";
            end
            caption = uilabel(key, 'Text', name + " · lower bounds", 'HorizontalAlignment', 'right');
            caption.Layout.Row = 1;
            caption.Layout.Column = 3;
        end
    end

    methods (Access = private)
        function postSetupFcn(comp)
            comp.ViewPanel.Units = 'normalized';
            comp.ViewPanel.Position = [0 0 1 1];
            comp.Preview = uigridlayout(comp.ViewPanel, [1 1]);
            uilabel(comp.Preview, 'Text', 'Plot geographic txsite and rxsite objects, with optional coverage data.', ...
                'HorizontalAlignment', 'center', 'WordWrap', 'on');
        end
    end

    methods (Access = protected)
        function update(comp)
            comp.ViewPanel.BackgroundColor = comp.BackgroundColor;
            comp.Preview.BackgroundColor = comp.BackgroundColor;
        end

        function setup(comp)
            comp.Position = [1 1 320 240];
            comp.ViewPanel = uipanel(comp);
            comp.ViewPanel.AutoResizeChildren = 'off';
            comp.ViewPanel.BorderType = 'none';
            comp.ViewPanel.Title = 'RF Site Globe';
            comp.ViewPanel.Position = [1 1 320 240];
            postSetupFcn(comp);
        end
    end
end
