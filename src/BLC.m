% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function varargout=BLC(data,dt,type)
%%%%%%%%%%%%%%%%%%%%%%%%%% BASELINE CORRECRTION %%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Input %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%    data: Ground motion record acceleration matrix or column vector
%    dt: Time interval of record
%    type: const (Constant)
%          linear (Linear)
%          quad (Quadratic)
%          cubic (Cubic)
%          ohsaki (Ohsaki)
%    units: m/s^2; s; none;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Output %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%    t: Time series
%    Acceleration: Acceleration after baseline correction
%    Velocity: Velocity after baseline correction
%    Displacement: Displacement after baseline correction
%    units: m/s^2; m/s; m
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
AccOrg=reshape(data',size(data,1)*size(data,2),1);
t=(0:dt:(length(AccOrg)-1)*dt)';
if strcmp('const',type)==1
    Acceleration=AccOrg-polyval(polyfit(t,AccOrg,0),t);
    Velocity=zeros(length(Acceleration),1);
    Displacement=zeros(length(Acceleration),1);
    Velocity(1,1)=0;
    Displacement(1,1)=0;
    for i=2:length(Acceleration)
        %     Velocity=cumtrapz(t(1:i),Acceleration(1:i));
        %     Displacement=cumtrapz(t(1:i),Velocity(1:i));
        deltaVelo=(Acceleration(i-1,1)+Acceleration(i,1))*dt/2;
        Velocity(i,1)=Velocity(i-1,1)+deltaVelo;
        deltaDisp=(Velocity(i-1,1)+Velocity(i,1))*dt/2;
        Displacement(i,1)=Displacement(i-1,1)+deltaDisp;
    end
elseif strcmp('linear',type)==1
    Acceleration=AccOrg-polyval(polyfit(t,AccOrg,1),t);
    Velocity=zeros(length(Acceleration),1);
    Displacement=zeros(length(Acceleration),1);
    Velocity(1,1)=0;
    Displacement(1,1)=0;
    for i=2:length(Acceleration)
        %     Velocity=cumtrapz(t(1:i),Acceleration(1:i));
        %     Displacement=cumtrapz(t(1:i),Velocity(1:i));
        deltaVelo=(Acceleration(i-1,1)+Acceleration(i,1))*dt/2;
        Velocity(i,1)=Velocity(i-1,1)+deltaVelo;
        deltaDisp=(Velocity(i-1,1)+Velocity(i,1))*dt/2;
        Displacement(i,1)=Displacement(i-1,1)+deltaDisp;
    end
elseif strcmp('quad',type)==1
    Acceleration=AccOrg-polyval(polyfit(t,AccOrg,2),t);
    Velocity=zeros(length(Acceleration),1);
    Displacement=zeros(length(Acceleration),1);
    Velocity(1,1)=0;
    Displacement(1,1)=0;
    for i=2:length(Acceleration)
        %     Velocity=cumtrapz(t(1:i),Acceleration(1:i));
        %     Displacement=cumtrapz(t(1:i),Velocity(1:i));
        deltaVelo=(Acceleration(i-1,1)+Acceleration(i,1))*dt/2;
        Velocity(i,1)=Velocity(i-1,1)+deltaVelo;
        deltaDisp=(Velocity(i-1,1)+Velocity(i,1))*dt/2;
        Displacement(i,1)=Displacement(i-1,1)+deltaDisp;
    end
elseif strcmp('cubic',type)==1
    Acceleration=AccOrg-polyval(polyfit(t,AccOrg,3),t);
    Velocity=zeros(length(Acceleration),1);
    Displacement=zeros(length(Acceleration),1);
    Velocity(1,1)=0;
    Displacement(1,1)=0;
    for i=2:length(Acceleration)
        %     Velocity=cumtrapz(t(1:i),Acceleration(1:i));
        %     Displacement=cumtrapz(t(1:i),Velocity(1:i));
        deltaVelo=(Acceleration(i-1,1)+Acceleration(i,1))*dt/2;
        Velocity(i,1)=Velocity(i-1,1)+deltaVelo;
        deltaDisp=(Velocity(i-1,1)+Velocity(i,1))*dt/2;
        Displacement(i,1)=Displacement(i-1,1)+deltaDisp;
    end
elseif strcmp('ohsaki',type)==1
    VelOrg=zeros(length(AccOrg),1);
    DispOrg=zeros(length(AccOrg),1);
    VelOrg(1,1)=0;
    DispOrg(1,1)=0;
    for m=2:length(AccOrg)
        %         VelOrg=cumtrapz(t(1:m),AccOrg(1:m));
        %         DispOrg=cumtrapz(t(1:m),VelOrg(1:m));
        deltaVeloOrg=(AccOrg(m-1,1)+AccOrg(m,1))*dt/2;
        VelOrg(m,1)=VelOrg(m-1,1)+deltaVeloOrg;
        deltaDispOrg=(VelOrg(m-1,1)+VelOrg(m,1))*dt/2;
        DispOrg(m,1)=DispOrg(m-1,1)+deltaDispOrg;
    end
    a11=28/13/t(end)^2*(2*VelOrg(end)-15/t(end)^5*trapz(t,DispOrg.*(3*t(end)*t.^2-2*t.^3)));
    a00=(VelOrg(end)-a11*t(end)^2/2)/t(end);
    Displacement=DispOrg-(a00.*t.^2/2+a11.*t.^3/6);
    Velocity=VelOrg-(a00.*t+a11.*t.^2/2);
    Acceleration=AccOrg-(a00+a11.*t);
elseif strcmp('Boore',type)==1
    [Acceleration,t1,t2]=Boore(data,dt);
    Velocity=cumsum(Acceleration)*dt;
    Displacement=cumsum(Velocity)*dt;
elseif strcmp('Wang',type)==1
    [Acceleration,Other_parameters(1,1)]=Wang(data,dt);
    Velocity=cumsum(Acceleration)*dt;
    Displacement=cumsum(Velocity)*dt;
elseif strcmp('Wu',type)==1
    [Acceleration,Other_parameters(1,1),Other_parameters(1,2),Other_parameters(1,3)]=WuWu(data,dt);
    Velocity=cumsum(Acceleration)*dt;
    Displacement=cumsum(Velocity)*dt;
elseif strcmp('IWAN',type)==1
    [Acceleration,Other_parameters(1,1),Other_parameters(1,2)]=IWAN(data,dt);
    Velocity=cumsum(Acceleration)*dt;
    Displacement=cumsum(Velocity)*dt;
elseif strcmp('KUN',type)==1
    Acceleration=data;
    Velocity=cumsum(Acceleration)*dt;
    Displacement=cumsum(Velocity)*dt;
end
if nargout==2
    varargout{1}=t;
    varargout{2}=Acceleration;
elseif nargout==4
    varargout{1}=t;
    varargout{2}=Acceleration;
    varargout{3}=Velocity;
    varargout{4}=Displacement;
end
end
