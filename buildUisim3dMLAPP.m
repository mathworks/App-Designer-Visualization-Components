function componentFile = buildUisim3dMLAPP()
%BUILDUISIM3DMLAPP Package the editable source as a Custom UI Component.
%   Uses MATLAB's App Designer serializer and an existing component template
%   to preserve the design canvas and editable setup/update callback data.

rootDir = fileparts(mfilename('fullpath'));
componentFile = fullfile(rootDir, 'uisim3d.mlapp');
sourceText = fileread(fullfile(rootDir, 'source', 'uisim3d.m'));
editableCode = regexp(sourceText, ...
    '(?s)% BEGIN USER CODE\r?\n(.*?)\r?\n\s*% END USER CODE', ...
    'tokens', 'once');
assert(~isempty(editableCode), 'uisim3d:MissingEditableCode', ...
    'The component source is missing its editable code markers.');

templateFile = fullfile(rootDir, 'uipolaraxes.mlapp');
deserializer = appdesigner.internal.serialization. ...
    SerializationFactory.createDeserializer(templateFile);
templateData = deserializer.getAppData();
designFigure = templateData.components.UIFigure;
figureCleanup = onCleanup(@() delete(designFigure));
designFigure.Visible = 'off';
designFigure.Position = [1 1 320 240];
panel = designFigure.Children(1);
panel.Title = 'Unreal Engine';
panel.BackgroundColor = [0.94 0.94 0.94];
panel.Position = [1 1 320 240];
panel.DesignTimeProperties.CodeName = 'UnrealPanel';
% App Designer substitutes this token when loading and generating code.
panel.DesignTimeProperties.ComponentCode = {
    'comp.ad_CODENAME_ad = uipanel(comp);'
    'comp.ad_CODENAME_ad.AutoResizeChildren = ''off'';'
    'comp.ad_CODENAME_ad.BorderType = ''none'';'
    'comp.ad_CODENAME_ad.Title = ''Unreal Engine'';'
    'comp.ad_CODENAME_ad.BackgroundColor = [0.94 0.94 0.94];'
    'comp.ad_CODENAME_ad.Position = [1 1 320 240];'
    };

serializer = appdesigner.internal.serialization.MLAPPSerializer( ...
    componentFile, designFigure);
serializer.OverwriteTargetFile = true;
serializer.ClassName = 'uisim3d';
serializer.MatlabCodeText = sourceText;
serializer.EditableSectionCode = cellstr(splitlines(string(editableCode{1})));
serializer.StartupCallback = struct('Name', 'postSetupFcn', ...
    'Code', {methodBody(sourceText, 'postSetupFcn')});
serializer.AppTypeData = struct('Methods', struct('update', ...
    struct('Name', 'update', 'Code', {methodBody(sourceText, 'update')})), ...
    'ManagedUserProperties', []);
serializer.Metadata.Name = 'uisim3d';
serializer.Metadata.AppType = 'CustomUIComponent';
serializer.Metadata.Summary = 'Unreal Engine viewer embedded in a panel';
serializer.Metadata.Description = ...
    'Load a sim3d.World at runtime with plot(component, world).';
serializer.Metadata.MinimumSupportedMATLABRelease = 'R2026b';
serializer.Metadata.ScreenshotMode = 'none';
serializer.save();
fprintf('Created Custom UI Component: %s\n', componentFile);
end

function body = methodBody(sourceText, methodName)
pattern = ['(?s)function ' methodName ...
    '\(comp\)\r?\n(.*?)\r?\n        end'];
match = regexp(sourceText, pattern, 'tokens', 'once');
assert(~isempty(match), 'uisim3d:MissingCallback', ...
    'The component source is missing callback %s.', methodName);
body = cellstr(splitlines(string(match{1})));
end
