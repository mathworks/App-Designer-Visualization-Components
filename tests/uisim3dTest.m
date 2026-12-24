classdef uisim3dTest < matlab.unittest.TestCase
    %UISIM3DTEST Verify the preview, public API, and scene lifecycle.

    properties (SetAccess = private)
        Figure matlab.ui.Figure
        Component
    end

    methods (TestClassSetup)
        function addComponentFolder(testCase)
            rootDir = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(rootDir));
        end
    end

    methods (TestMethodSetup)
        function createPreview(testCase)
            testCase.Figure = uifigure(Visible='off');
            testCase.addTeardown(@() delete(testCase.Figure));
            testCase.Component = uisim3d(testCase.Figure);
            drawnow;
        end
    end

    methods (Test)
        function previewDoesNotCreateWorld(testCase)
            testCase.verifyEmpty(testCase.Component.World);
            testCase.verifyEmpty(testCase.Component.Viewer);
            testCase.verifyEqual(testCase.Component.Panel.Title, 'Unreal Engine');
        end

        function titleAndBackgroundCanBeConfigured(testCase)
            testCase.Component.Title = 'Vehicle scene';
            testCase.Component.BackgroundColor = [0.2 0.3 0.4];
            drawnow;

            testCase.verifyEqual(testCase.Component.Panel.Title, 'Vehicle scene');
            testCase.verifyEqual(testCase.Component.Panel.BackgroundColor, [0.2 0.3 0.4]);
        end

        function panelResizesWithComponent(testCase)
            testCase.Component.Position = [10 10 500 350];
            drawnow;

            testCase.verifyEqual(testCase.Component.Panel.Position(3:4), ...
                [500 350], AbsTol=2);
        end

        function invalidWorldRaisesTargetedError(testCase)
            testCase.verifyError(@() plot(testCase.Component, []), ...
                'uisim3d:InvalidWorld');
        end

        function controlsRequireWorld(testCase)
            testCase.verifyError(@() run(testCase.Component), 'uisim3d:NoWorld');
            testCase.verifyError(@() pause(testCase.Component), 'uisim3d:NoWorld');
            testCase.verifyError(@() resume(testCase.Component), 'uisim3d:NoWorld');
        end

        function closeEmptyPreviewIsIdempotent(testCase)
            close(testCase.Component);
            close(testCase.Component);

            testCase.verifyTrue(isvalid(testCase.Component));
            testCase.verifyEmpty(testCase.Component.World);
            testCase.verifyEmpty(testCase.Component.Viewer);
        end
    end

    methods (Test, TestTags = {'Integration', 'Slow'})
        function attachingSameWorldReusesViewer(testCase)
            world = testCase.createWorld();
            testCase.addTeardown(@() close(testCase.Component));
            firstViewer = plot(testCase.Component, world);
            secondViewer = plot(testCase.Component, world);

            testCase.verifyEqual(firstViewer, secondViewer);
            testCase.verifyEqual(testCase.Component.World, world);
            testCase.verifyEqual(ancestor(firstViewer, 'uipanel'), ...
                testCase.Component.Panel);
            testCase.verifyEqual(ancestor(firstViewer, 'figure'), testCase.Figure);
        end

        function closeReleasesViewerAndPreservesWorld(testCase)
            world = testCase.createWorld();
            testCase.addTeardown(@() close(testCase.Component));
            viewer = plot(testCase.Component, world);
            close(testCase.Component);

            testCase.verifyFalse(isvalid(viewer));
            testCase.verifyTrue(isvalid(world));
            testCase.verifyEmpty(testCase.Component.World);
            testCase.verifyEmpty(testCase.Component.Viewer);
        end

        function deletionPreservesParentAndWorld(testCase)
            world = testCase.createWorld();
            viewer = plot(testCase.Component, world);
            delete(testCase.Component);

            testCase.verifyFalse(isvalid(viewer));
            testCase.verifyTrue(isvalid(world));
            testCase.verifyTrue(isvalid(testCase.Figure));
        end
    end

    methods (Access = private)
        function world = createWorld(testCase)
            % The R2026b viewer opens a progress dialog on its parent figure.
            if isempty(meta.class.fromName('sim3d.ui.UnrealViewer'))
                testCase.Figure.Visible = 'on';
            end
            testCase.Component.ShowProgressDialog = false;
            world = sim3d.World();
            testCase.addTeardown(@() delete(world));
        end
    end
end
