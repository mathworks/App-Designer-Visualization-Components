function [component, world, fig] = runuisim3dDemo()
%RUNUISIM3DDEMO Run uisim3d_demo.mlapp and return its scene handles.
%   [component, world, fig] = runUisim3dDemo returns the component and scene.
%   Close the figure to release the engine. The caller retains the World.
%
%   Copyright 2026 The MathWorks, Inc.

app = uisim3d_demo;
component = app.UnrealView;
world = component.World;
fig = app.UIFigure;
end
