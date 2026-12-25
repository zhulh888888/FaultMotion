% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function FaultMotionEnglishInputs(app)
% Keep App Designer's numeric properties for the computation callbacks.
% Text editors bypass the locale-specific validation in NumericEditField.
% Fit both full loading mode names in the empty field without shrinking typed text.
modeBox = app.LoadModeEditField;
modeTextSize = modeBox.FontSize;
modeBox.ValueChangingFcn = @(src,ev) fitModeHint(src,ev.Value,modeTextSize);
modeBox.ValueChangedFcn = @(src,ev) fitModeHint(src,ev.Value,modeTextSize);
fitModeHint(modeBox,modeBox.Value,modeTextSize);
common = {'MaxDispmmEditField','DispRatemmsEditField','DurationsEditField','TimeStepsEditField'};
labels = {'Max. Disp.','Disp. Rate','Duration','Time Step'};
bindGroup(app.ParameterSettingsPanel,app.RunandSaveFiguresandTablesButton,common,labels);
bindGroup(app.ParameterSettingsPanel_2,app.RunandSaveFiguresandTablesButton_2, ...
    [strcat(common,'_2'),{'RedFactorEditField'}],[labels,{'Red. Factor'}]);
bindGroup(app.ParameterSettingsPanel_3,app.RunandSaveFiguresandTablesButton_3, ...
    {'LPCutoffHzEditField','GMRecordCountEditField','PGAgalEditField', ...
    'SeismicIntensityEditField','ResidualDispcmEditField','PotentialMwEditField'}, ...
    {'LP Cutoff','GM Record Count','PGA','Seismic Intensity','Residual Disp.','Potential Mw'});

    function bindGroup(panel,button,names,captions)
        originalTitle = panel.Title;
        originalRun = button.ButtonPushedFcn;
        count = numel(names);
        lastValue = zeros(1,count);
        controls = gobjects(1,count);
        fields = gobjects(1,count);
        for k=1:count
            model = app.(names{k});
            controls(k) = model;
            lastValue(k) = model.Value;
            view = uieditfield(panel,'text','Tag',['FM_' names{k}], ...
                'Position',model.Position,'FontName',model.FontName, ...
                'FontSize',model.FontSize,'FontWeight',model.FontWeight, ...
                'FontAngle',model.FontAngle,'FontColor',model.FontColor, ...
                'HorizontalAlignment',model.HorizontalAlignment, ...
                'Enable',model.Enable,'Editable',model.Editable, ...
                'Value',num2str(model.Value,15),'Placeholder','Required', ...
                'Tooltip',[captions{k} ': enter a number.']);
            fields(k) = view;
            model.Visible = 'off';
            view.ValueChangingFcn = @(~,ev) feedback(k,ev.Value);
            view.ValueChangedFcn = @(~,ev) commit(k,ev.Value);
        end
        % Preserve keyboard traversal order within each panel.
        order = panel.Children;
        keep = true(size(order));
        for k=1:count
            keep(order==fields(k)) = false;
        end
        base = order(keep);
        reordered = gobjects(0,1);
        for k=1:numel(base)
            idx = find(controls==base(k),1);
            if ~isempty(idx), reordered(end+1,1)=fields(idx); end
            reordered(end+1,1)=base(k);
        end
        panel.Children = reordered;
        button.ButtonPushedFcn = @submit;

        function syncEnable()
            for j=1:count
                fields(j).Enable = controls(j).Enable;
                if strcmp(controls(j).Enable,'off')
                    fields(j).Value = num2str(controls(j).Value,15);
                    fields(j).BackgroundColor = controls(j).BackgroundColor;
                end
            end
        end
        function [ok,v] = feedback(j,str)
            str = strtrim(str);
            v = str2double(str);
            ok = ~isempty(regexp(str,'^[+-]?(?:[0-9]+\.?[0-9]*|\.[0-9]+)(?:[eE][+-]?[0-9]+)?$','once')) ...
                && isreal(v) && isfinite(v);
            if ok
                fields(j).BackgroundColor = controls(j).BackgroundColor;
                fields(j).Tooltip = [captions{j} ': enter a number.'];
            else
                fields(j).BackgroundColor = [1 .89 .89];
                fields(j).Tooltip = [captions{j} ': value must be a number.'];
            end
            bad = false;
            for m=1:count
                if strcmp(fields(m).Enable,'on') && ~isequal(fields(m).BackgroundColor,controls(m).BackgroundColor)
                    bad = true;
                    break;
                end
            end
            if bad
                panel.Title = 'Enter a number';
            else
                panel.Title = originalTitle;
            end
        end
        function ok = commit(j,str)
            [ok,v] = feedback(j,str);
            if ~ok, return; end
            if controls(j).Value ~= v
                controls(j).Value = v;
                lastValue(j) = v;
                callback = controls(j).ValueChangedFcn;
                if ~isempty(callback), callback(controls(j),[]); end
                syncEnable();
                feedback(j,fields(j).Value);
            end
        end
        function submit(src,ev)
            % Respect direct numeric assignments by other MATLAB callers.
            syncEnable();
            for j=1:count
                if controls(j).Value ~= lastValue(j)
                    lastValue(j) = controls(j).Value;
                    fields(j).Value = num2str(lastValue(j),15);
                end
                if strcmp(controls(j).Enable,'on') && ~feedback(j,fields(j).Value)
                    panel.Title = 'Enter a number';
                    if ismethod(fields(j),'focus'), focus(fields(j)); end
                    return
                end
            end
            originalRun(src,ev);
        end
    end
end

function fitModeHint(box,value,normalSize)
if isempty(value)
    box.FontSize = 15;
else
    box.FontSize = normalSize;
end
end
