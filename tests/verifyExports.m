% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function verifyExports(folder,mode)
% Check the three FP records exported by BOTH loading modes to a fresh folder.
% mode is either 'demo' or 'paper'. This script never modifies the files.
switch lower(mode)
    case 'demo'
        names = {'SYN03','SYN02','SYN01'};
        target = 50;
        refPGA = [299.6 299.4 300.0];
        refPD = [49.9 -50.0 50.1];
    case 'paper'
        names = {'TCU049.txt','TCU071.txt','TCU057.txt'};
        target = 118;
        refPGA = [452.266 451.079 452.752];
        refPD = [-118.363 118.011 118.441];
    otherwise
        error('Select demo or paper.');
end
for k=1:3
    name = sprintf('Rank-%02d-%s-FP',k,names{k});
    a = readmatrix(fullfile(folder,'Simultaneous-Double Scaling-FP', ...
        [name '-Simultaneous.xlsx']),'Sheet','Time Histories','NumHeaderLines',1);
    b = readmatrix(fullfile(folder,'Fault-First-Double Scaling-FP', ...
        [name '-Fault-First.xlsx']),'Sheet','Time Histories','NumHeaderLines',1);
    assert(size(a,2)==4 && size(b,2)==4 && all(isfinite(a(:))) && all(isfinite(b(:))));
    assert(all(diff(a(:,1))>0) && all(diff(b(:,1))>0));
    pga = max(abs(a(:,2)));
    pd = tailMean(a);
    assert(abs(pga-refPGA(k))<0.11 && abs(pd-refPD(k))<0.11,'Unexpected values for %s',name);
    assert(abs(b(end,3))<1e-5 && abs(b(1,4))<1e-5,'Unexpected endpoint for %s',name);
    [gap,idx] = min(abs(b(:,1)-(target/0.1+10)));
    assert(gap<1e-6 && abs(b(idx,4)-target)<1e-5 && abs(b(idx,3))<1e-5);
    assert(abs(tailMean(b)-target)<1e-5 && abs(b(end,4)-target)<1e-5);
    fprintf('%s   PGA %.6f gal   PD %.6f cm   joined %.3f s   final %.6f cm\n', ...
        name,pga,pd,b(idx,1),b(end,4));
end
end

function pd = tailMean(a)
dt = a(2,1)-a(1,1);
first = max(1,round(size(a,1)-5/dt));
pd = mean(a(first:end,4));
end
