% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [a,v,d]=FaultMotionJoin(as,vs,ds,aq,vq,dq)
% Keep the single shared boundary. No inherited velocity in the earthquake stage.
if any(abs([as(end),vs(end),aq(1),vq(1),dq(1)])>1e-8)
    error('FaultMotion:IncompatibleJoin','Check the motion states at the shared sample.');
end
a=[as(:);aq(2:end)];v=[vs(:);vq(2:end)];d=[ds(:);ds(end)+dq(2:end)];
end
