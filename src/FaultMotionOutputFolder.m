% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function folder = FaultMotionOutputFolder(parent,name)
% Keep each run separate, including when a previous version used other names.
folder = fullfile(parent,name);
runNumber = 1;
while isfile(folder) || (isfolder(folder) && hasResults(folder))
    runNumber = runNumber + 1;
    folder = fullfile(parent,sprintf('%s-Run-%02d',name,runNumber));
end
end

function yes = hasResults(folder)
entries = dir(folder);
yes = any(~ismember({entries.name},{'.','..'}));
end
