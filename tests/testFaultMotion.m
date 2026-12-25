% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function testFaultMotion
% Run from the repository root with addpath tests; testFaultMotion
root = fileparts(fileparts(mfilename('fullpath')));
src = fullfile(root,'src');
old = path;
guard = onCleanup(@() path(old)); %#ok<NASGU>
addpath(src,'-begin');
assert(strcmpi(which('FaultMotion'),fullfile(src,'FaultMotion.mlapp')), ...
    'Another copy of FaultMotion takes precedence. Change the current folder.');
assert(strcmpi(which('FaultMotionEnglishInputs'),fullfile(src,'FaultMotionEnglishInputs.m')), ...
    'Missing or shadowed English numeric input helper.');
assert(~isempty(which('butter')) && ~isempty(which('filtfilt')), ...
    'Signal Processing Toolbox is required.');
assert(isfile(fullfile(src,'logo.png')) && isfile(fullfile(src,'resized-logo (1).png')));
checkInputs(src,3);
resources = fullfile(src,'resources');
if isfolder(resources)
    checkInputs(resources,89);
end
% Include both endpoints of a five-second window and preserve the sign.
[p,k] = FaultMotionPD(-(0:10)',1);
assert(k == 6 && p == -7.5);
assert(FaultMotionPD([1;2;3],0.02) == 2);
dt = 0.01;
[a,v,d] = Stick_slip(50,dt);
assert(numel(d)==51001 && abs(d(end)-50)<1e-8 && abs(v(end))<1e-10);
assert(abs(max(v)-0.1)<1e-8);
s = load(fullfile(src,'EMS_ChiChi88_matfile','SYN03.mat'));
x = s.ACC_PN_eBASCO(:,1);
[~,x,~,~] = Filt(x,dt,'butter','low',4,30,'off','off');
x = x(:)*300/max(abs(x));
[x,~,~] = Lin(x,dt,50,0);
u = cumsum(cumsum(x(:)))*dt^2;
assert(abs(max(abs(x))-300)<1 && abs(FaultMotionPD(u,dt)-50)<0.2);
[~,hp,~,~] = Filt(x,dt,'butter','high',4,0.05,'off','off');
[~,aq,vq,dq] = FaultMotionQuake(hp,dt);
[A,V,D] = FaultMotionJoin(a,v,d,aq,vq,dq);
assert(numel(D)==numel(d)+numel(dq)-1);
assert(abs(V(end))<1e-6 && abs(D(end)-50)<1e-6 && abs(FaultMotionPD(D,dt)-50)<1e-6);
assert(all(isfinite([A(:);V(:);D(:)])));
fprintf('PASS: inputs, signed PD, slip, filtering, dual scaling and sequential join.\n');
end

function checkInputs(base,n)
records = dir(fullfile(base,'EMS_ChiChi88_matfile','*.mat'));
catalog = readcell(fullfile(base,'GMPD_flatfile_Software.xlsx'),'Sheet',1);
keys = string(catalog(2:end,1));
assert(numel(records)==n && numel(keys)==n && isequal(sort(keys),sort(string({records.name})')), ...
    'Expected %d distinct filenames matching the first sheet.',n);
for j=1:n
    p = fullfile(records(j).folder,records(j).name);
    vars = whos('-file',p);
    for field = {'ACC_eBASCO','ACC_PN_eBASCO'}
        k = find(strcmp({vars.name},field{1}),1);
        assert(~isempty(k) && vars(k).size(2)>=2,'Missing components in %s',p);
    end
    assert(any(ismember({vars.name},{'Infor','Infor1'})),'Missing time step metadata in %s',p);
end
fprintf('Matched %d record files to the catalog.\n',n);
end
