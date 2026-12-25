% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [ACC,t1,t2]=IWAN(ACC,dt)

t=dt:dt:dt*length(ACC);
points=find(abs(ACC)>=50);
t1=points(1)*dt;
t2=points(end)*dt;
VEL=cumsum(ACC)*dt; 
p=polyfit(t(points(end):end),VEL(points(end):end)',1);
af=p(1);
if t2==t1
ACC(points(end):end)=ACC(points(end):end)-af;
else
am=(p(1)*t2+p(2))/(t2-t1);
ACC(points(1):points(end))=ACC(points(1):points(end))-am;
ACC(points(end):end)=ACC(points(end):end)-af;
end
end