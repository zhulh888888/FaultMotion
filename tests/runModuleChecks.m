% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function runModuleChecks(folder,scenario)
% Exercise actual App Designer callbacks. Choose folder at each save prompt.
% Run in a clean MATLAB session with a fresh, empty absolute output directory.
scenario = validatestring(scenario,{'demo','paper'});
root = fileparts(fileparts(mfilename('fullpath')));
src = fullfile(root,'src');
assert(isfolder(folder) && isempty(setdiff({dir(folder).name},{'.','..'})), ...
    'Select an empty output folder.');
assert(isfolder(fullfile(src,'resources')) == strcmp(scenario,'paper'), ...
    'Install resources only for the paper run.');
old = path;
restore = onCleanup(@() path(old)); %#ok<NASGU>
addpath(src,'-begin');
testFaultMotion;
exercise(folder,scenario);
end

function exercise(folder,scenario)
app = FaultMotion;
guard = onCleanup(@() delete(app)); %#ok<NASGU>
drawnow;
fprintf('Running %s in %s. Select this folder at all four prompts: %s\n',scenario,which('FaultMotion'),folder);
for k=1:3
    tabs = {app.FaultCreepActionTab,app.StickSlipActionTab,app.StrongEarthquakeFaultActionTab};
    app.TabGroup.SelectedTab = tabs{k}; drawnow;
    keys = {'MaxDispmmEditField','MaxDispmmEditField_2','GMRecordCountEditField'};
    field = findall(app.UIFigure,'Tag',['FM_' keys{k}]);
    assert(isscalar(field));
    oldValue = field.Value;
    editNumber(app,keys{k},'abc');
    assert(contains(field.Tooltip,'value must be a number'));
    editNumber(app,keys{k},oldValue);
    assert(contains(field.Tooltip,'enter a number'));
    if k<3
        names = {'MaxDispmmEditField','DispRatemmsEditField','DurationsEditField','TimeStepsEditField'};
        if k==1
            values = [200 1 200 0.25];
            app.FileNameEditField.Value = 'HaywardCreep';
            button = app.RunandSaveFiguresandTablesButton;
        else
            names = [strcat(names,'_2'),{'RedFactorEditField'}];
            values = [24.4 1 26.4 0.01 0.1];
            app.FileNameEditField_2.Value = 'HaiwenStickSlip';
            button = app.RunandSaveFiguresandTablesButton_2;
        end
        for j=1:numel(names)
            editNumber(app,names{j},num2str(values(j),15));
        end
        button.ButtonPushedFcn(button,[]); drawnow;
        if k==1
            checkMotion(folder,'HaywardCreep',1,200,1,200,0.25);
        else
            checkMotion(folder,'HaiwenStickSlip','Parallel to Fault Plane',24.4,1,26.4,0.01);
            checkMotion(folder,'HaiwenStickSlip','Perpendicular to Fault Plane',2.44,0.1,26.4,0.01);
        end
    else
        if strcmp(scenario,'demo')
            modes = {'Sync','Slip first'}; targets = {'300','50'};
        else
            modes = {'Simultaneous','Fault-First'}; targets = {'451.11','118'};
        end
        app.GMComponentEditField.Value = 'FP';
        editNumber(app,'LPCutoffHzEditField','30');
        editNumber(app,'GMRecordCountEditField','3');
        editNumber(app,'PGAgalEditField',targets{1});
        editNumber(app,'ResidualDispcmEditField',targets{2});
        button = app.RunandSaveFiguresandTablesButton_3;
        for j=1:2
            app.LoadModeEditField.Value = modes{j};
            app.AmpScalingEditField.Value = 'Dual';
            fprintf('Running %s / Dual / FP\n',modes{j});
            button.ButtonPushedFcn(button,[]); drawnow;
            assert(strcmp(app.LoadModeEditField.Value,modes{j}) && strcmp(app.AmpScalingEditField.Value,'Dual'));
        end
        verifyExports(folder,scenario);
    end
end
fprintf('PASS: %s - three GUI modules, English validation and both loading modes.\n',scenario);
end

function editNumber(app,key,value)
f = findall(app.UIFigure,'Tag',['FM_' key]);
f.Value = value;
f.ValueChangedFcn(f,struct('Value',value));
end

function checkMotion(folder,name,sheet,offset,speed,duration,dt)
file = fullfile(folder,[name '.xlsx']);
assert(isfile(fullfile(folder,[name '.png'])) && isfile(file),'Missing export: %s',file);
x = readmatrix(file,'Sheet',sheet,'NumHeaderLines',1);
t = (0:round(duration/dt))'*dt;
assert(isequal(size(x),[numel(t),4]) && all(isfinite(x(:))) && max(abs(x(:,1)-t))<1e-8);
v = speed*ones(size(t));
if ischar(sheet), v = speed*min([ones(size(t)),t/2,(duration-t)/2],[],2); end
assert(max(abs(x(:,3)-v))<1e-7 && max(abs(x(:,4)-cumtrapz(t,v)))<1e-7);
assert(abs(x(end,4)-offset)<1e-7);
fprintf('PASS: %s, %d samples, %.6g mm, peak %.6g mm/s\n',name,numel(t),x(end,4),max(x(:,3)));
end