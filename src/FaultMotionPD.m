% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [pd,first] = FaultMotionPD(dis,dt)
% Signed mean over the last 5 s including both endpoints. Short traces use all samples.
validateattributes(dis,{'numeric'},{'real','vector','nonempty','finite'},mfilename,'dis');
validateattributes(dt,{'numeric'},{'real','scalar','positive','finite'},mfilename,'dt');
n = numel(dis);
first = max(1,round(n - 5/dt));
pd = mean(dis(first:n));
end
