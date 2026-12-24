classdef geographicViewersTest < matlab.unittest.TestCase
    % Verify the two embedded viewers with real scenario and propagation data.

    methods (TestClassSetup)
        function addPackToPath(testCase)
            root = fileparts(fileparts(mfilename('fullpath')));
            testCase.applyFixture(matlab.unittest.fixtures.PathFixture(root));
        end
    end

    methods (Test)
        function satelliteViewerStaysInPanel(testCase)
            testCase.assumeFalse(isMATLABReleaseOlderThan('R2027a'), ...
                'The R2026b native satellite viewer rejects panel parents.');
            fig = uifigure('Visible','off');
            testCase.addTeardown(@() delete(fig));
            comp = uisatelliteviewer(fig);
            testCase.verifyEmpty(comp.Viewer);
            start = datetime(2026,12,24,12,0,0,'TimeZone','UTC');
            sc = satelliteScenario(start,start+hours(1),60);
            sc.AutoShow = false;
            sat = satellite(sc,6871000,0.001,51.6,15,0,0);
            groundStation(sc,42.36,-71.06);
            viewer = plot(comp,sc);
            showAll(viewer);
            testCase.verifyEqual(ancestor(viewer.Parent,'figure'),fig);
            testCase.verifyEqual(plot(comp,sc),viewer);
            close(comp);
            testCase.verifyFalse(isvalid(viewer));
            testCase.verifyTrue(isvalid(sat) && isvalid(sc) && isvalid(fig));
        end

        function rfGlobePlotsCalculatedSamplesAndSites(testCase)
            fig = uifigure('Visible','off');
            testCase.addTeardown(@() delete(fig));
            comp = uirfsiteglobe(fig);
            testCase.verifyEmpty(comp.Globe);
            tx = txsite('Latitude',42.36,'Longitude',-71.06);
            rx = rxsite('Latitude',42.37,'Longitude',-71.05);
            pd = coverage(tx,'freespace','Map','none','MaxRange',1500,'Resolution',250);
            globe = plot(comp,tx,rx,pd);
            testCase.verifyEqual(ancestor(globe.Parent,'figure'),fig);

            [values,lat,lon] = getDataVariable(pd);
            good = isfinite(values) & isfinite(lat) & isfinite(lon);
            layers = globe.Children;
            points = arrayfun(@(h) [h.LatitudeData(:), h.LongitudeData(:)], ...
                layers, 'UniformOutput', false);
            expected = [lat(good), lon(good); tx.Latitude, tx.Longitude; rx.Latitude, rx.Longitude];
            testCase.verifyEqual(sortrows(vertcat(points{:})),sortrows(expected));

            testCase.verifyError(@() plot(comp,tx,rx,42),'uirfsiteglobe:InvalidCoverage');
            testCase.verifyEqual(comp.Globe,globe);
            sitesOnly = plot(comp,tx,rx);
            testCase.verifyFalse(isvalid(globe));
            testCase.verifyNumElements(sitesOnly.Children,2);
            close(comp);
            testCase.verifyTrue(isvalid(fig));
            testCase.verifyEmpty(comp.Globe);
        end
    end
end
