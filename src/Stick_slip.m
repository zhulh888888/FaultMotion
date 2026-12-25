% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [acc,vel,dis]=Stick_slip(Dmax,dt,ramp)
% Slip stage of sequential loading only. cm, s. Half-cosine speed ramps.
if nargin<3, ramp=10; end
validateattributes(dt,{'numeric'},{'scalar','positive','finite','real'});
validateattributes(Dmax,{'numeric'},{'scalar','positive','finite','real'});
validateattributes(ramp,{'numeric'},{'scalar','positive','finite','real'});
% Round up the effective duration to keep peak speed <= 0.1 cm/s.
m=max(2,ceil((Dmax/0.1)/dt-1e-10)); r=min(m,max(2,round(ramp/dt)));
if m+r>2e7, error('FaultMotion:SlipLength','Slip stage exceeds 20 million intervals. Check units and sample interval.'); end
rise=sin(pi*(0:r)'/r); rise([1 end])=0;
acc=zeros(m+r+1,1); acc(1:r+1)=rise; acc(m+1:end)=-rise;
% Shared point for triangular speed profile is zero acceleration.
acc=acc*(Dmax/(m*dt)/(sum(rise)*dt));
vel=cumtrapz(acc)*dt;vel(r+1:m+1)=Dmax/(m*dt);
vel(m+1:end)=flipud(vel(1:r+1));
dis=cumtrapz(vel)*dt;
% Symmetry avoids accumulation error over long constant-speed portions.
dis(r+1:m+1)=dis(r+1)+(0:m-r)'*(Dmax/m);
dis(m+1:end)=Dmax-flipud(dis(1:r+1));
end
