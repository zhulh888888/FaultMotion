% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [ACC,VEL,DIS,t1,t2,t3,t4]=Lin(ACC,dt,df,type)
%% Yuanzheng Lin_A new baseline correction method for near-fault strong-motion records based on the target final displacement

[ACC,t1,t2]=IWAN(ACC,dt);
VEL=cumsum(ACC)*dt; 
DIS=cumsum(VEL)*dt;
% df1=mean(DIS(round(t2/dt):end,1));
df1=FaultMotionPD(DIS,dt);
d_deta=df-df1;

PGV=max(abs(VEL));
tp=find(abs(VEL)==PGV)*dt;

if type==1%the near-fault ground motion record with a single large velocity pulse
    Alfa=2*(tp-t1)/(t2-t1);
else%the near-fault ground motion record is multi-pulses or a non-pulse-like type
    Alfa=1;
end
Alfa=0.55;
t3=(1-Alfa)*t1+Alfa*t2;
t4=(t1+t3)/2;
ap=4*d_deta/Alfa^2/(t2-t1)^2;
ACC(round(t1/dt):round(t4/dt))=ACC(round(t1/dt):round(t4/dt))+ap;
ACC(round(t4/dt):round(t3/dt))=ACC(round(t4/dt):round(t3/dt))-ap;

VEL=cumsum(ACC)*dt; 
mean_vel=mean(VEL(round(t2/dt):end));
VEL(round(t2/dt):end)=VEL(round(t2/dt):end)-mean_vel;
DIS=cumsum(VEL)*dt;
end