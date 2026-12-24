classdef demoAppsTest < matlab.unittest.TestCase
    %DEMOAPPSTEST Verifies the packaged App Designer demonstration apps.

    properties (TestParameter)
        DemoName = struct( ...
            uiaxesm_demo="uiaxesm_demo", ...
            uibubblecloud_demo="uibubblecloud_demo", ...
            uiconfusionchart_demo="uiconfusionchart_demo", ...
            uigeoaxes_demo="uigeoaxes_demo", ...
            uigeobubble_demo="uigeobubble_demo", ...
            uiheatmap_demo="uiheatmap_demo", ...
            uimapaxes_demo="uimapaxes_demo", ...
            uiorthosliceviewer_demo="uiorthosliceviewer_demo", ...
            uiparallelplot_demo="uiparallelplot_demo", ...
            uipattern_demo="uipattern_demo", ...
            uipolaraxes_demo="uipolaraxes_demo", ...
            uirfsiteglobe_demo="uirfsiteglobe_demo", ...
            uisatelliteviewer_demo="uisatelliteviewer_demo", ...
            uiscatterhistogram_demo="uiscatterhistogram_demo", ...
            uisliceviewer_demo="uisliceviewer_demo", ...
            uismithplot_demo="uismithplot_demo", ...
            uisim3d_demo="uisim3d_demo", ...
            uivolshow_demo="uivolshow_demo", ...
            uiwordcloud_demo="uiwordcloud_demo")
    end

    properties (SetAccess = private)
        ProjectRoot (1, 1) string
    end

    methods (TestClassSetup)
        function setUpDemoPath(testCase)
            testCase.ProjectRoot = string( ...
                fileparts(fileparts(mfilename("fullpath"))));
            testCase.applyFixture( ...
                matlab.unittest.fixtures.PathFixture( ...
                testCase.ProjectRoot));
            setupPanelWrappedComponents;
        end
    end

    methods (Test)
        function testSim3dDemoDesignView(testCase)
            appFile = char(fullfile(testCase.ProjectRoot, "uisim3d_demo.mlapp"));
            appdesigner.internal.application.getComponentAdapterMap();
            [outcome, design] = appdesigner.internal.application.loadApp(appFile);
            testCase.assertEqual(outcome.Status, 'success');
            provider = appdesigner.internal.serialization.util.ComponentProvider.instance();
            fig = provider.getUIFigure(appFile);
            testCase.addTeardown(@() delete(fig));

            testCase.verifyEmpty(design.ErroredComponents.CodeNames);
            view = fig.Children.Children;
            testCase.assertClass(view, 'uisim3d');
            testCase.verifyEmpty(view.World);
            testCase.verifyEmpty(view.Viewer);
            testCase.verifyEqual(design.CodeData.StartupFcn.Name, 'startupFcn');
        end

        function testEmbeddedClassMatchesFilename( ...
                testCase, DemoName)
            codeText = demoAppsTest.readCode( ...
                testCase.ProjectRoot, DemoName);
            classToken = regexp( ...
                codeText, "^classdef\s+(\w+)", "tokens", "once");

            testCase.verifyEqual(string(classToken{1}), DemoName);
        end

        function testHasNoMachineSpecificPaths(testCase, DemoName)
            codeText = demoAppsTest.readCode( ...
                testCase.ProjectRoot, DemoName);
            machineSpecificPath = regexp( ...
                codeText, ...
                "(?i)([A-Z]:\\Users\\|/Users/[^/]+/)", ...
                "match");

            testCase.verifyEmpty(machineSpecificPath);
        end

        function testOnlyGeneratedAnalyzerAdvisoryRemains( ...
                testCase, DemoName)
            demoFile = fullfile( ...
                testCase.ProjectRoot, DemoName + ".mlapp");
            issues = checkcode(char(demoFile), "-id", "-struct");
            issueIds = string({issues.id});

            testCase.verifyTrue(all(issueIds == "INUSD"));
            testCase.verifyLessThanOrEqual(numel(issues), 1);
        end
    end

    methods (Test, TestTags = ["Integration", "Slow"])
        function testRuntimeLaunch(testCase, DemoName)
            if DemoName == "uisatelliteviewer_demo"
                testCase.assumeFalse(isMATLABReleaseOlderThan('R2027a'), ...
                    'The embedded satellite scenario viewer requires R2027a.');
            end
            app = feval(DemoName);
            testCase.addTeardown(@() delete(app));
            uiFigure = demoAppsTest.findUIFigure(app);
            % Both viewport checks need a visible window.
            if ~ismember(DemoName, ["uisim3d_demo", "uirfsiteglobe_demo"])
                uiFigure.Visible = "off";
            end
            drawnow;

            testCase.verifyEqual(string(class(app)), DemoName);
            testCase.verifyTrue(isvalid(uiFigure));
            switch DemoName
                case "uirfsiteglobe_demo"
                    import matlab.unittest.constraints.Eventually
                    import matlab.unittest.constraints.IsEqualTo
                    globe = app.uirfsiteglobe.Globe;
                    testCase.verifyEqual(ancestor(globe.Parent, 'figure'), uiFigure);
                    % Two site markers plus the calculated coverage layers.
                    testCase.verifyGreaterThan(numel(globe.Children), 2);

                    windowSize = uiFigure.Position(3:4);
                    padding = app.GridLayout.Padding;
                    width = windowSize(1) - sum(padding([1 3]));
                    rows = globe.Parent.Parent.RowHeight;
                    legendHeight = sum([rows{2:end}]);
                    testCase.assertThat(@() globe.Parent.Position(2:3), ...
                        Eventually(IsEqualTo([1 + legendHeight, width])));
                    mapSize = globe.Parent.InnerPosition(3:4);
                    for delta = [-240 50; -150 20]
                        uiFigure.Position(3:4) = windowSize + delta.';
                        testCase.verifyThat(@() globe.Parent.InnerPosition(3:4), ...
                            Eventually(IsEqualTo(mapSize + delta.')));
                    end
                case "uisatelliteviewer_demo"
                    component = app.uisatelliteviewer;
                    testCase.verifyEqual(ancestor(component.Viewer.Parent, 'figure'), uiFigure);
                    testCase.verifyEqual(string(component.Scenario.Satellites.Name), "DemoSat");
                    testCase.verifyEqual(string(component.Scenario.GroundStations.Name), "Boston");
            end
        end
    end

    methods (Static, Access = private)
        function uiFigure = findUIFigure(app)
            propertyNames = properties(app);
            propertyValues = cellfun( ...
                @(name) app.(name), propertyNames, ...
                UniformOutput=false);
            isUIFigure = cellfun( ...
                @(value) isa(value, "matlab.ui.Figure"), ...
                propertyValues);
            uiFigure = propertyValues{find(isUIFigure, 1)};
        end

        function codeText = readCode(projectRoot, demoName)
            demoFile = fullfile(projectRoot, demoName + ".mlapp");
            reader = appdesigner.internal.serialization.FileReader( ...
                char(demoFile));
            codeText = string(readMATLABCodeText(reader));
        end
    end
end
