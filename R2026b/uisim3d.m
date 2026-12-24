classdef uisim3d < matlab.ui.componentcontainer.ComponentContainer
    %UISIM3D Unreal Engine viewer wrapped in a custom App Designer component.
    %   viewer = plot(component, world) embeds a sim3d.World in the panel.
    %   run(component) starts the scene paused for interactive navigation.
    %   pause, resume, and close control the attached world's simulation.
    %   Deleting the component closes its engine connection while preserving
    %   the caller's World object. Rendering requires Simulink 3D Animation
    %   R2026b or later. The design canvas uses a lightweight placeholder.
    %   
    %   This is the editable source for uisim3d.mlapp. Rebuild with
    %   buildUisim3dMLAPP.m; use uisim3d.mlapp in App Designer.
    %   See also UISIM3DVIEWER, SIM3D.WORLD
    %   
    %   Copyright 2026 The MathWorks, Inc.

    % Properties that correspond to underlying components
    properties (Access = private, Transient, NonCopyable)
        UnrealPanel matlab.ui.container.Panel
    end

    % BEGIN USER CODE
    properties (Dependent, SetAccess = private, Transient, NonCopyable)
        Panel
    end

    methods
        function panel = get.Panel(comp)
            panel = comp.UnrealPanel;
        end
    end

    properties
        Title (1, 1) string = "Unreal Engine"
        ShowProgressDialog (1, 1) logical = true
    end

    properties (SetAccess = private, Transient, NonCopyable)
        Viewer = []
        World = []
    end

    properties (Access = private, Transient, NonCopyable)
        ViewportLayout matlab.ui.container.GridLayout
        Placeholder matlab.ui.control.Label
    end

    methods
        function viewer = plot(comp, world)
            %PLOT Attach a world without starting its simulation.
            if ~isa(world, 'sim3d.World') || ~isscalar(world) || ~isvalid(world)
                error('uisim3d:InvalidWorld', ...
                    'The scene must be a valid scalar sim3d.World object.');
            end
            if isempty(which('uisim3dviewer'))
                error('uisim3d:ViewerUnavailable', ...
                    'Rendering requires Simulink 3D Animation R2026b or later.');
            end
            if ~isempty(comp.World) && isequal(comp.World, world) && ...
                    ~isempty(comp.Viewer) && isvalid(comp.Viewer)
                viewer = comp.Viewer;
                return;
            end

            close(comp);
            options = {};
            viewerType = meta.class.fromName('sim3d.ui.UnrealViewer');
            if ~isempty(viewerType) && any(strcmp({viewerType.PropertyList.Name}, 'ShowProgressDialog'))
                options = {'ShowProgressDialog', comp.ShowProgressDialog};
            end
            viewer = uisim3dviewer(comp.ViewportLayout, world, options{:});
            viewer.Layout.Row = 1;
            viewer.Layout.Column = 1;
            comp.World = world;
            comp.Viewer = viewer;
            comp.Placeholder.Visible = 'off';
        end

        function run(comp, varargin)
            %RUN Start or run the attached world's simulation.
            comp.requireWorld();
            if isempty(varargin)
                run(comp.World, 0.02, inf, 0);
            else
                run(comp.World, varargin{:});
            end
        end

        function pause(comp)
            %PAUSE Pause the attached world's simulation.
            comp.requireWorld();
            pause(comp.World);
        end

        function resume(comp)
            %RESUME Resume the attached world's simulation.
            comp.requireWorld();
            resume(comp.World);
        end

        function close(comp)
            %CLOSE Release the scene and return to the empty preview.
            world = comp.World;
            viewer = comp.Viewer;
            comp.World = [];
            comp.Viewer = [];
            if ~isempty(viewer) && isvalid(viewer)
                delete(viewer);
            end
            if ~isempty(comp.Placeholder) && isvalid(comp.Placeholder)
                comp.Placeholder.Visible = 'on';
            end
            if ~isempty(world) && isvalid(world)
                close(world);
            end
        end

        function delete(comp)
            for index = 1:numel(comp)
                close(comp(index));
            end
        end
    end

    methods (Access = private)
        function requireWorld(comp)
            if isempty(comp.World) || ~isvalid(comp.World)
                error('uisim3d:NoWorld', ...
                    'Call plot(component, world) before controlling the simulation.');
            end
        end
    end
    % END USER CODE

    % Callbacks that handle component events
    methods (Access = private)
        function postSetupFcn(comp)
            comp.ViewportLayout = uigridlayout(comp.Panel, [1 1]);
            comp.ViewportLayout.Padding = [0 0 0 0];
            comp.ViewportLayout.RowHeight = {'1x'};
            comp.ViewportLayout.ColumnWidth = {'1x'};
            comp.Placeholder = uilabel(comp.ViewportLayout, ...
                Text='Load a sim3d.World from an app callback to display an Unreal Engine scene.', ...
                HorizontalAlignment='center', VerticalAlignment='center', ...
                WordWrap='on');
        end
    end

    methods (Access = protected)
        function update(comp)
            comp.Panel.Position = [1 1 max(comp.Position(3), 1) ...
                max(comp.Position(4), 1)];
            comp.Panel.Title = comp.Title;
            comp.Panel.BackgroundColor = comp.BackgroundColor;
            comp.ViewportLayout.BackgroundColor = comp.BackgroundColor;
            if ~isempty(comp.Viewer) && isvalid(comp.Viewer) && ...
                    isprop(comp.Viewer, 'ShowProgressDialog')
                comp.Viewer.ShowProgressDialog = comp.ShowProgressDialog;
            end
        end

        function setup(comp)
            comp.Position = [1 1 320 240];
            comp.UnrealPanel = uipanel(comp);
            comp.UnrealPanel.AutoResizeChildren = 'off';
            comp.UnrealPanel.BorderType = 'none';
            comp.UnrealPanel.Title = 'Unreal Engine';
            comp.UnrealPanel.BackgroundColor = [0.94 0.94 0.94];
            comp.UnrealPanel.Position = [1 1 320 240];
            postSetupFcn(comp);
        end
    end
end
