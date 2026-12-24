# MATLAB App Designer Visualization Components
[![Open in MATLAB Online](https://www.mathworks.com/images/responsive/global/open-in-matlab-online.svg)](https://matlab.mathworks.com/open/github/v1?repo=mathworks/App-Designer-Visualization-Components)
[![View on File Exchange](https://www.mathworks.com/matlabcentral/images/matlab-file-exchange.svg)](https://www.mathworks.com/matlabcentral/fileexchange/184727)

## Custom Visualization UI Components

This repository contains 20 custom UI components that make additional
MATLAB&reg; visualization objects available in App Designer. The components
wrap charts, axes, and image viewers that are not available as standard
drag-and-drop App Designer components.

Without these components, adding visualizations such as geographic axes,
polar axes, and image or volume viewers requires custom construction,
parenting, and lifecycle code.

Each component can be placed and resized in an app, configured through its
public properties, and updated programmatically.

## Included Components

| Component | Wrapped visualization | Component Library category | Required product |
| --- | --- | --- | --- |
| `uigeoaxes` | Geographic axes | `Visualization - Axes & Maps` | MATLAB |
| `uimapaxes` | Projected map axes | `Visualization - Axes & Maps` | Mapping Toolbox&trade; |
| `uiaxesm` | Classic axesm-based map | `Visualization - Axes & Maps` | Mapping Toolbox |
| `uipolaraxes` | Polar axes | `Visualization - Axes & Maps` | MATLAB |
| `uiheatmap` | Heatmap chart | `Visualization - Charts` | MATLAB |
| `uiparallelplot` | Parallel coordinates plot | `Visualization - Charts` | MATLAB |
| `uistackedplot` | Stacked plot | `Visualization - Charts` | MATLAB |
| `uiscatterhistogram` | Scatter plot with marginal histograms | `Visualization - Charts` | MATLAB |
| `uismithplot` | Smith chart | `Visualization - RF & Antennas` | RF Toolbox&trade;, Antenna Toolbox&trade;, or SerDes Toolbox&trade; |
| `uiwordcloud` | Word cloud | `Visualization - Charts` | MATLAB |
| `uibubblecloud` | Bubble cloud | `Visualization - Charts` | MATLAB |
| `uigeobubble` | Geographic bubble chart | `Visualization - Axes & Maps` | MATLAB |
| `uiconfusionchart` | Confusion matrix chart | `Visualization - Charts` | Statistics and Machine Learning Toolbox&trade; or Deep Learning Toolbox&trade; |
| `uisliceviewer` | 2-D slice viewer for 3-D image data | `Visualization - Image & Volume` | Image Processing Toolbox&trade; |
| `uiorthosliceviewer` | Orthogonal slice viewer for 3-D image data | `Visualization - Image & Volume` | Image Processing Toolbox |
| `uivolshow` | Interactive 3-D volume visualization | `Visualization - Image & Volume` | Image Processing Toolbox |
| `uipattern` | Antenna radiation pattern | `Visualization - RF & Antennas` | Antenna Toolbox |
| `uisim3d` | Embedded Unreal Engine scene | `Visualization - Simulation` | Simulink 3D Animation (R2026b+) |
| `uisatelliteviewer` | Native Satellite Scenario Viewer | `Visualization - Simulation` | Aerospace Toolbox or Satellite Communications Toolbox (R2027a+) |
| `uirfsiteglobe` | Geographic RF sites and coverage samples on a 3-D globe | `Visualization - RF & Antennas` | Mapping Toolbox (R2026b+) and a toolbox providing `txsite`, `rxsite`, and `coverage` |

## Features

- **App Designer integration**: Add visualizations to apps as reusable custom
  components.
- **Design-time layout**: Position and resize components in App Designer.
- **Programmatic updates**: Load or replace data from app callbacks.
- **Access to wrapped objects**: Customize the underlying chart or viewer when
  more control is needed.
- **Examples included**: Demonstration apps show how to configure and update
  the components.

## Setup

Choose the file format for your MATLAB release:

| MATLAB release | Files to use |
| --- | --- |
| R2026b or newer | The text versions in [`R2026b/`](R2026b/README.md). |
| Earlier supported releases | The original `.mlapp` files in this folder. See [MathWorks Products](#mathworks-products) for release and toolbox requirements. |

The R2026b folder contains complete `.m` versions of all 20 custom components
and 19 demos. The components and seven demos use conventional MATLAB class
exports; edit their code in the MATLAB Editor and use the original `.mlapp`
files for visual design. The other 12 demos use the native App Designer
`.m`/`.xml` format. Keep each of those pairs together for both running and
visual editing. See the [format details](R2026b/README.md#editing-and-file-layout)
for the seven conventional demo exports.

Choose one version per MATLAB session. Restart MATLAB when switching
versions, and avoid recursively adding this repository with `genpath`.
MATLAB's Current Folder takes precedence over other folders on the path.

### R2026b Text Versions

Set the `R2026b` folder as MATLAB's Current Folder, then run:

```matlab
cd("path/to/App-Designer-Visualization-Components/R2026b")
addpath(pwd)
componentNames = setupPanelWrappedComponents;
```

If the Component Library still shows the old list, save your work and reopen App Designer. Use
[`R2026b/doc/GettingStarted.m`](R2026b/doc/GettingStarted.m) for the text
versions, and run demos by their unchanged names, such as `uipolaraxes_demo`.
See the [R2026b guide](R2026b/README.md) for editing and folder contents.

### Original App Designer Files

1. Download or clone this repository.
2. In MATLAB, navigate to the repository folder.
3. Run:

   ```matlab
   componentNames = setupPanelWrappedComponents
   ```

4. If the Component Library still shows the old list, save your work and
   reopen App Designer.
5. Open or create an app and locate each component in its assigned Component
   Library category. The categories are listed in the
   [Included Components](#included-components) table and defined in
   [`resources/appDesigner.json`](resources/appDesigner.json).
6. Drag a component onto the App Designer canvas and configure it using the
   Component Browser or app code.

## Getting Started

For the original `.mlapp` versions, open
[`doc/GettingStarted.m`](doc/GettingStarted.m) in the MATLAB Live Editor for
a runnable introduction. The corresponding text-version guide is
[`R2026b/doc/GettingStarted.m`](R2026b/doc/GettingStarted.m).

```matlab
open("doc/GettingStarted.m")
```

Use the component's public methods and properties from App Designer callbacks.
For example, load the sample MRI volume into an orthogonal slice viewer:

```matlab
load mri
V = squeeze(D);
plot(app.uiorthosliceviewer, V)
```

The examples below assume that App Designer assigned the component property
the same name as its class, such as `app.uiheatmap`. If you renamed a
component, use its name from the Component Browser instead.

### Using the `plot` Methods

Twelve components provide a `plot` method that follows the syntax of the
wrapped MATLAB function or viewer constructor:

```matlab
object = plot(component, dataArguments)
object = plot(component, dataArguments, Name=Value)
```

- Pass the App Designer component as the first input.
- After the component input, use the same data arguments and name-value
  arguments documented for the wrapped MATLAB function.
- Do not specify `Parent`. The component manages the parent container.
- The output is the underlying MATLAB chart or viewer object. The output is
  optional if you only need to display the data.
- For wrapped charts and viewers, calling `plot` again replaces the underlying
  object, so a handle returned by an earlier call is no longer valid.
  `uipattern` instead updates and reuses its existing surface.

For example, these native and component calls use equivalent data arguments:

```matlab
nativeChart = heatmap(data, ColorbarVisible="off");
wrappedChart = plot(app.uiheatmap, data, ...
    ColorbarVisible="off");
```

The sections below list the principal supported syntaxes. Follow the linked
MathWorks documentation for complete input and name-value options.

## Component Gallery and Usage

### Geographic Axes (`uigeoaxes`)

<img src="geoaxes_icon.png" alt="Geographic axes component icon" width="96">

Use `geoplot`, `geoscatter`, `geobubble`, or `geodensityplot` with the
component as the first input. Use `geobasemap` and `geolimits` to control the
map display.

<img src="component-screenshots/uigeoaxes.png" alt="Geographic axes component" width="720">

```matlab
latitude = [42.36 40.71];
longitude = [-71.06 -74.01];

geoplot(app.uigeoaxes, latitude, longitude, "-o")
geobasemap(app.uigeoaxes, "streets-light")
```

### Projected Map Axes (`uimapaxes`)

<img src="mapaxes_icon.png" alt="Projected map axes component icon" width="96">

Use `uimapaxes` to display geographic data in a projected coordinate
reference system. The component contains a Mapping Toolbox `MapAxes` object,
not a UI axes. Use `geoplot`, `geoscatter`, and `geolimits` with the component
as the first input.

<img src="component-screenshots/uimapaxes.png" alt="Projected map axes component showing a route from New York to Boston" width="720">

```matlab
app.uimapaxes.ProjectedCRS = projcrs(26918);

latitude = [42.36 40.71];
longitude = [-71.06 -74.01];

geoplot(app.uimapaxes, latitude, longitude, "-o")
geolimits(app.uimapaxes, [40 43], [-75 -70])
title(app.uimapaxes, "Boston to New York")
```

Call `newmap` to clear the map and apply another projection:

```matlab
newmap(app.uimapaxes, projcrs(3857))
```

Set `MapLayout` and `ScalebarVisible` to control the map display. Access the
wrapped object through the read-only `MapAxes` property for additional
customization.

`MapAxes` does not support `geobasemap` or `geodensityplot`. Use
`uigeoaxes` when the app requires a tiled basemap or a geographic density
plot.

### Classic Map Axes (`uiaxesm`)

<img src="axesm_icon.png" alt="Classic map axes component icon" width="96">

Use `uiaxesm` for classic Mapping Toolbox workflows that are not available
with geographic axes or `mapaxes`, including `plotm`, `geoshow`, `surfacem`,
`meshm`, `contourm`, `patchm`, map frames, graticules, and geographic labels.
The component hosts an `axesm`-based map inside the app.

<img src="component-screenshots/uiaxesm.png" alt="Classic axesm-based map of the contiguous United States" width="720">

Configure the projection with `resetmap`, then pass the component as the first
input to classic map display functions:

```matlab
resetmap(app.uiaxesm, "eqaconic", ...
    MapLatLimit=[24 50], ...
    MapLonLimit=[-125 -66], ...
    MapParallels=[29.5 45.5], ...
    Origin=[0 -96 0])

states = readgeotable("usastatelo.shp");
geoshow(app.uiaxesm, states, ...
    FaceColor=[0.90 0.93 0.84], ...
    EdgeColor=[0.40 0.43 0.38])

hold(app.uiaxesm, "on")
plotm(app.uiaxesm, ...
    [34.0522 41.8781 40.7128], ...
    [-118.2437 -87.6298 -74.0060], "-o")
```

Use `gridm`, `framem`, `mlabel`, and `plabel` to control classic map
decorations. The read-only `MapAxes` property provides access to the wrapped
MATLAB axes. Changing `MapProjection`, `MapLatitudeLimits`, or
`MapLongitudeLimits` rebuilds the map and clears its plotted content.

Choose `uiaxesm` for classic projection and `*m` functionality. Choose
`uimapaxes` for modern `projcrs`, `geoplot`, and `geoscatter` workflows, or
`uigeoaxes` for tiled basemaps.

### Polar Axes (`uipolaraxes`)

<img src="polaraxes_icon.png" alt="Polar axes component icon" width="96">

Use the component as the first input to `polarplot`, `polarscatter`, or
`polarhistogram`.

<img src="component-screenshots/uipolaraxes.png" alt="Polar axes component" width="720">

```matlab
theta = linspace(0, 2*pi, 200);
rho = abs(sin(3*theta));

polarplot(app.uipolaraxes, theta, rho)
title(app.uipolaraxes, "Polar Plot")
```

### Heatmap (`uiheatmap`)

<img src="heatmap_icon.png" alt="Heatmap component icon" width="96">

Assign a numeric matrix to `ColorData`, or use `setData` to update the matrix
and its axis labels together. The `plot` method accepts the data arguments of
[`heatmap`](https://www.mathworks.com/help/matlab/ref/heatmap.html).

<img src="component-screenshots/uiheatmap.png" alt="Heatmap component" width="720">

```matlab
chart = plot(component, colorData)
chart = plot(component, xValues, yValues, colorData)
chart = plot(component, tableData, xVariable, yVariable)
chart = plot(component, ___, Name=Value)
```

```matlab
data = magic(5);
xLabels = {'A','B','C','D','E'};
yLabels = {'1','2','3','4','5'};

setData(app.uiheatmap, data, xLabels, yLabels)
app.uiheatmap.Title = "Heatmap";
```

### Parallel Coordinates Plot (`uiparallelplot`)

<img src="parallelplot_icon.png" alt="Parallel coordinates component icon" width="96">

Pass a numeric matrix or table to `plot`. Set `GroupData` to color observations
by group. The remaining inputs follow
[`parallelplot`](https://www.mathworks.com/help/matlab/ref/parallelplot.html).

<img src="component-screenshots/uiparallelplot.png" alt="Parallel coordinates component" width="720">

```matlab
chart = plot(component, matrixData)
chart = plot(component, tableData)
chart = plot(component, ___, Name=Value)
```

```matlab
data = rand(12, 4);
plot(app.uiparallelplot, data)

app.uiparallelplot.GroupData = categorical(randi(3, 12, 1));
app.uiparallelplot.Title = "Parallel Coordinates";
```

### Stacked Plot (`uistackedplot`)

<img src="stackedplot_icon.png" alt="Stacked plot component icon" width="96">

Create a timetable or table and assign it to `SourceTable`. Use
`DisplayVariables` to select which variables appear in the stacked plot.

<img src="component-screenshots/uistackedplot.png" alt="Stacked plot component" width="720">

```matlab
time = (datetime(2026,1,1) + days(0:19))';
temperature = 20 + randn(20,1);
pressure = 100 + randn(20,1);

app.uistackedplot.SourceTable = ...
    timetable(time, temperature, pressure);
app.uistackedplot.DisplayVariables = ...
    ["temperature" "pressure"];
```

### Scatter Histogram (`uiscatterhistogram`)

<img src="scatterhistogram_icon.png" alt="Scatter histogram component icon" width="96">

Pass x- and y-data to `plot`. The method also accepts the same data arguments
and name-value options as
[`scatterhistogram`](https://www.mathworks.com/help/matlab/ref/scatterhistogram.html).

<img src="component-screenshots/uiscatterhistogram.png" alt="Scatter histogram component" width="720">

```matlab
chart = plot(component, xValues, yValues)
chart = plot(component, tableData, xVariable, yVariable)
chart = plot(component, ___, Name=Value)
```

```matlab
x = randn(100,1);
y = 0.6*x + randn(100,1);

plot(app.uiscatterhistogram, x, y)
app.uiscatterhistogram.Title = "Scatter Histogram";
```

### Smith Plot (`uismithplot`)

<img src="smithplot_icon.png" alt="Smith plot component icon" width="96">

Pass complex data, frequency and complex data, or network-parameter data to
`plot`. Use `addData` to add another data series without replacing the chart.
See the [`smithplot`](https://www.mathworks.com/help/rf/ref/smithplot.html)
documentation for the supported network-parameter inputs.

<img src="component-screenshots/uismithplot.png" alt="Smith plot component" width="720">

```matlab
chart = plot(component, complexData)
chart = plot(component, frequency, complexData)
chart = plot(component, networkData, ___)
chart = plot(component, ___, Name=Value)
```

```matlab
angle = linspace(0, 2*pi, 100);
gamma = 0.6*exp(1i*angle);

plot(app.uismithplot, gamma)
app.uismithplot.TitleTop = "Reflection Coefficient";
```

### Word Cloud (`uiwordcloud`)

<img src="wordcloud_icon.png" alt="Word cloud component icon" width="96">

Pass words and their corresponding sizes to `plot`. You can also set
`WordData` and `SizeData` directly. The method follows
[`wordcloud`](https://www.mathworks.com/help/matlab/ref/wordcloud.html).

<img src="component-screenshots/uiwordcloud.png" alt="Word cloud component" width="720">

```matlab
chart = plot(component, words, sizeData)
chart = plot(component, tableData, wordVariable, sizeVariable)
chart = plot(component, categoricalData)
chart = plot(component, ___, Name=Value)
```

```matlab
words = ["MATLAB" "App" "Designer" "Charts"];
sizes = [10 7 5 4];

plot(app.uiwordcloud, words, sizes)
app.uiwordcloud.Title = "Word Cloud";
```

### Bubble Cloud (`uibubblecloud`)

<img src="bubblecloud_icon.png" alt="Bubble cloud component icon" width="96">

Pass bubble sizes and labels to `plot`. Set `Title`, `LegendTitle`, and
`LegendVisible` through the component properties. The method follows
[`bubblecloud`](https://www.mathworks.com/help/matlab/ref/bubblecloud.html).

<img src="component-screenshots/uibubblecloud.png" alt="Bubble cloud component" width="720">

```matlab
chart = plot(component, sizes)
chart = plot(component, sizes, labels)
chart = plot(component, sizes, labels, groups)
chart = plot(component, tableData, sizeVariable, ___)
chart = plot(component, ___, Name=Value)
```

```matlab
sizes = [10 7 5 3];
labels = ["MATLAB" "Apps" "Charts" "Data"];

plot(app.uibubblecloud, sizes, labels)
app.uibubblecloud.Title = "Bubble Cloud";
```

### Geographic Bubble Chart (`uigeobubble`)

<img src="geobubble_icon.png" alt="Geographic bubble chart component icon" width="96">

Pass latitude, longitude, and bubble-size data to `plot`. Use `Basemap` and
`MapLayout` to customize the map. The method accepts the data arguments of
[`geobubble`](https://www.mathworks.com/help/matlab/ref/geobubble.html).

<img src="component-screenshots/uigeobubble.png" alt="Geographic bubble chart component" width="720">

```matlab
chart = plot(component, latitude, longitude)
chart = plot(component, latitude, longitude, sizeData)
chart = plot(component, latitude, longitude, sizeData, colorData)
chart = plot(component, tableData, latitudeVariable, longitudeVariable)
chart = plot(component, ___, Name=Value)
```

```matlab
latitude = [42.36 40.71];
longitude = [-71.06 -74.01];
sizes = [12 8];

plot(app.uigeobubble, latitude, longitude, sizes)
app.uigeobubble.Basemap = "streets-light";
```

### Confusion Matrix Chart (`uiconfusionchart`)

<img src="confusionchart_icon.png" alt="Confusion matrix component icon" width="96">

Pass known and predicted class labels to `plot`. Use `Normalization`,
`RowSummary`, and `ColumnSummary` to control the displayed statistics.
The method follows
[`confusionchart`](https://www.mathworks.com/help/stats/confusionchart.html).

<img src="component-screenshots/uiconfusionchart.png" alt="Confusion matrix component" width="720">

```matlab
chart = plot(component, trueLabels, predictedLabels)
chart = plot(component, confusionMatrix)
chart = plot(component, confusionMatrix, classLabels)
chart = plot(component, ___, Name=Value)
```

```matlab
actual = categorical([1 1 2 2 3 3]);
predicted = categorical([1 2 2 2 3 1]);

plot(app.uiconfusionchart, actual, predicted)
app.uiconfusionchart.Title = "Classification Results";
```

### Slice Viewer (`uisliceviewer`)

<img src="sliceviewer_icon.png" alt="Slice viewer component icon" width="96">

Load a 3-D image volume and pass it to `plot`. Set `SliceDirection` to `"X"`,
`"Y"`, or `"Z"` to choose the initial slicing direction. Name-value arguments
follow [`sliceViewer`](https://www.mathworks.com/help/images/ref/sliceviewer.html).

<img src="component-screenshots/uisliceviewer.png" alt="Slice viewer component" width="720">

```matlab
viewer = plot(component, volumeData)
viewer = plot(component, volumeData, Name=Value)
```

```matlab
load mri
V = squeeze(D);

plot(app.uisliceviewer, V)
app.uisliceviewer.SliceDirection = "Z";
```

### Orthogonal Slice Viewer (`uiorthosliceviewer`)

<img src="orthosliceviewer_icon.png" alt="Orthogonal slice viewer component icon" width="96">

Pass a 3-D image volume to `plot` to display three linked orthogonal slices.
Use `CrosshairEnable` and `ScaleFactors` to configure the viewer.
Name-value arguments follow
[`orthosliceViewer`](https://www.mathworks.com/help/images/ref/orthosliceviewer.html).

<img src="component-screenshots/uiorthosliceviewer.png" alt="Orthogonal slice viewer component" width="720">

```matlab
viewer = plot(component, volumeData)
viewer = plot(component, volumeData, Name=Value)
```

```matlab
load mri
V = squeeze(D);

plot(app.uiorthosliceviewer, V)
app.uiorthosliceviewer.CrosshairEnable = "on";
```

### Volume Visualization (`uivolshow`)

<img src="volshow_icon.png" alt="Volume visualization component icon" width="96">

Pass a 3-D image volume to `plot`. After loading the data, set
`RenderingStyle`, `BackgroundGradient`, or `Denoising` to customize the
display. Additional inputs follow
[`volshow`](https://www.mathworks.com/help/images/ref/volshow.html).

<img src="component-screenshots/uivolshow.png" alt="3-D volume visualization component" width="720">

```matlab
volume = plot(component, volumeData)
volume = plot(component, volumeData, renderingConfig)
volume = plot(component, volumeData, Name=Value)
```

```matlab
load mri
V = squeeze(D);

plot(app.uivolshow, V)
app.uivolshow.RenderingStyle = "MaximumIntensityProjection";
```

### Antenna Radiation Pattern (`uipattern`)

<img src="uipattern_icon.png" alt="Antenna radiation pattern component icon" width="96">

The Antenna Toolbox `pattern` method does not support a parent container or
UI axes. `uipattern` calls `pattern` for numeric outputs and renders the
result as an interactive 3-D surface in its own UI axes. Add `uipattern` to an
app from **Visualization - RF & Antennas** in the Component Library, then call
its `plot` method from a callback. Data arguments and name-value options follow
[`pattern`](https://www.mathworks.com/help/antenna/ref/cavity.pattern.html).

Unlike the native pattern viewer, this component does not include the
Show/Hide/Overlay Antenna menu. Use the axes toolbar to rotate, pan, zoom, and
inspect the rendered pattern.

<img src="component-screenshots/uipattern.png" alt="Antenna radiation pattern component" width="720">

```matlab
surfaceObject = plot(component, antennaObject, frequency)
surfaceObject = plot(component, antennaObject, frequency, ...
    azimuth, elevation)
surfaceObject = plot(component, ___, Name=Value)
```

For example, place `uipattern` in an app and add the following code to a button
callback:

```matlab
antennaObject = design(cavity, 1e9);
plot(app.uipattern, antennaObject, 1e9, ...
    Type="directivity")
```

To control the angular sampling:

```matlab
azimuth = -180:5:180;
elevation = -90:5:90;

plot(app.uipattern, antennaObject, 1e9, ...
    azimuth, elevation, Type="directivity")
```

Set `DynamicRange`, `Colormap`, `ShowColorbar`, and `Title` to customize the
component display:

```matlab
app.uipattern.Title = "Cavity Pattern at 1 GHz";
app.uipattern.DynamicRange = 30;
app.uipattern.ShowColorbar = "on";
app.uipattern.Colormap = turbo(256);
```

See `uipattern_demo.mlapp`, or `R2026b/uipattern_demo.m` with its companion
XML file, for a complete App Designer example.

### Unreal Engine component (`uisim3d`)

<img src="sim3d_icon.png" alt="Unreal Engine component icon" width="96">

Use `uisim3d.mlapp`, a self-contained App Designer Custom UI Component.
Its Component Library registration is in `resources/appDesigner.json`, as for
the other components. Run `setupPanelWrappedComponents`, then drag **uisim3d**
from **Visualization - Simulation** onto your app. Setup registers the supplied
metadata, including the icon and the light and dark previews.

<img src="component-screenshots/uisim3d.png" alt="Embedded Unreal Engine scene with a blue cube and an orange sphere" width="720">

You can also open `uisim3d.mlapp` directly in App Designer to edit its panel
and component code:

```matlab
appdesigner('uisim3d.mlapp')
```

The text source is retained in `source/uisim3d.m` for
review and rebuilding with `buildUisim3dMLAPP.m`. The XML in
`source/uisim3d.xml` is retained from the earlier programmatic version; the
`.mlapp` has no XML dependency.

The component displays a lightweight placeholder on the design canvas. In an
app's startup function or button callback, attach a world and start the engine:

```matlab
world = sim3d.World();
actor = sim3d.Actor();
createShape(actor, 'box');
actor.Color = [0.12 0.48 0.90];
add(world, actor);

plot(app.uisim3d, world);
run(app.uisim3d);
```

`run(component)` starts the scene paused for interactive navigation. For a
timed simulation, use `run(component, sampleTime, stopTime, pauseTime)`.
`pause(component)`, `resume(component)`, and `close(component)` forward the
simulation controls. `component.Viewer` exposes the viewer returned by
`uisim3dviewer`. `component.World` exposes the attached world.
`Title` and `BackgroundColor` configure the panel. `ShowProgressDialog`
controls the progress dialog on viewers that support that property.
Grid layouts keep the viewer fitted to its panel as the app resizes.

Replacing the scene, calling `close`, or deleting the component releases its
viewer and closes the attached world's engine connection. The caller's World
object remains valid. Rendering requires Simulink 3D Animation R2026b or later.
Open the editable demo with `appdesigner('uisim3d_demo.mlapp')`. Design View
shows the component placeholder. Click **Run** to create the example world in
`startupFcn` and start the viewer. From the Command Window, use
`[component, world, fig] = runUisim3dDemo()` to get the three scene handles.

### Satellite orbits and ground stations

<img src="satelliteviewer_icon.png" alt="Satellite scenario viewer component icon" width="96">

Add **uisatelliteviewer** to the app. Put the following in `startupFcn`,
using the component name from your Component Browser. Turning off `AutoShow`
before adding assets keeps MATLAB from opening a separate viewer.

<img src="component-screenshots/uisatelliteviewer.png" alt="Satellite scenario viewer showing DemoSat’s orbit over North America and the Boston ground station" width="720">

```matlab
t0 = datetime(2026,12,24,12,0,0,'TimeZone','UTC');
sc = satelliteScenario(t0, t0 + hours(2), 60);
sc.AutoShow = false;
satellite(sc, 6871000, 0.001, 51.6, 15, 0, 0, 'Name', 'DemoSat');
groundStation(sc, 42.36, -71.06, 'Name', 'Boston');
viewer = plot(app.uisatelliteviewer, sc);
showAll(viewer);
```

A Play button can call `play(app.uisatelliteviewer.Scenario)`. Calling
`close(app.uisatelliteviewer)` releases the embedded viewer and preserves
the scenario. MATLAB R2026b rejects a panel when constructing the native
viewer. This workflow was tested in R2027a prerelease.
Open the editable example with `appdesigner('uisatelliteviewer_demo.mlapp')`
and click **Run** to display the orbit and ground station.

### RF transmitters, receivers, and calculated coverage

<img src="rfsiteglobe_icon.png" alt="RF site globe component icon" width="96">

Add **uirfsiteglobe** to the app. This callback calculates received power
using free-space propagation and flat terrain, then displays the samples on
a Mapping Toolbox globe inside the app.

<img src="component-screenshots/uirfsiteglobe.png" alt="Boston transmitter and receiver on the Streets basemap with color-coded received power and a dBm legend" width="720">

```matlab
tx = txsite('Name','Boston TX','Latitude',42.36,'Longitude',-71.06, ...
    'TransmitterFrequency',900e6,'AntennaHeight',20);
rx = rxsite('Name','Boston RX','Latitude',42.37,'Longitude',-71.05);
pd = coverage(tx,'freespace','Map','none','MaxRange',3000,'Resolution',150);
globe = plot(app.uirfsiteglobe, tx, rx, pd);
```

Call `plot(app.uirfsiteglobe, tx, rx)` for sites alone, or pass `[]` for
either site type. The color key gives the lower bound of each band for the
selected `pd.DataVariableName`. The globe uses flat terrain and displays
geographic antenna heights above that surface. Native Site Viewer features
such as Cartesian building models and ray tracing visualization use MATLAB's
separate `siteviewer` window.
Open the editable example with `appdesigner('uirfsiteglobe_demo.mlapp')`
and click **Run** to see the two Boston sites and the transmitter's coverage map.

Most components include a corresponding `*_demo.mlapp` file with a complete
App Designer example and a text version in `R2026b/`.

## MathWorks Products

The original `.mlapp` distribution supports MATLAB R2024a or newer.
The three embedded viewers have additional release requirements listed in the component table. The text versions
in `R2026b/` require MATLAB R2026b or newer. Components marked **MATLAB** in
the table above have no additional product requirement.

Some wrapped functions accept inputs supplied by more than one product. In
particular, `uismithplot` accepts compatible network-parameter objects from
RF Toolbox, Antenna Toolbox, and SerDes Toolbox. `uipattern` dispatches to the
`pattern` method implemented by the supplied antenna object; the documented
workflow uses Antenna Toolbox.

### System Requirements

[Operating system requirements](https://www.mathworks.com/support/requirements/previous-releases.html)

## License

The license is available in [license.txt](license.txt).

---

## Development

Run the fast test suite from the repository root:

```matlab
suite = testsuite("tests");
isSlow = arrayfun(@(test) any(string(test.Tags) == "Slow"), suite);
results = run(suite(~isSlow));
assertSuccess(results)
```

Runtime construction tests are tagged separately because graphics startup can
take longer:

```matlab
results = run(testsuite("tests", Tag="Slow"));
assertSuccess(results)
```
