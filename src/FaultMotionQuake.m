% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [t,a,v,d]=FaultMotionQuake(highpass,dt)
% Sequential branch. Constrained smooth baseline after high-pass and cubic detrend.
% Units cm/s^2 and s. Adjustable research weights, not design tolerances.
validateattributes(highpass,{'numeric'},{'vector','real','nonempty','finite'});
validateattributes(dt,{'numeric'},{'real','scalar','positive','finite'});
[t,z,~,~]=BLC(highpass(:),dt,'cubic');t=t(:);z=z(:);
n=numel(z);T=(n-1)*dt;
if T<=5 || n<10, error('FaultMotion:ShortMotion','A record longer than 5 s is required for the constrained tail.');end
% Half-cosine edge taper over 0.10 s removes endpoint acceleration jumps.
z=z.*(0.5-0.5*cos(pi*min(1,min(t,T-t)/0.1)));z([1 end])=0;
[~,k]=FaultMotionPD(z,dt); tail=k:n;
m=min([n-2,240,floor(2*T)]);
B=sin((pi*t/T)*(1:m));B([1 end],:)=0;
V=cumtrapz(B,1)*dt; D=cumtrapz(V,1)*dt;
v0=cumtrapz(z)*dt;d0=cumtrapz(v0)*dt;
% Three hard constraints: terminal velocity, terminal displacement and tail mean.
C=[V(end,:);D(end,:);mean(D(tail,:),1)];
rhs=-[v0(end);d0(end);mean(d0(tail))];
if rank(C)<3, error('FaultMotion:ConstraintRank','Dependent baseline constraints.');end
c0=lsqminnorm(C,rhs);Z=null(C);
% Minimize ||B*c||^2 + ||w.*(d0+D*c)||^2 on the constraint null space.
w=ones(n,1)*(2*pi*0.05)^2;w(tail)=(2*pi*0.5)^2;
L=[B;w.*D];b=[zeros(n,1);-w.*d0];
c=c0+Z*((L*Z)\(b-L*c0));
a=z+B*c;v=cumtrapz(a)*dt;d=cumtrapz(v)*dt;
if any(~isfinite(d)) || max(abs([v(end),d(end),FaultMotionPD(d,dt)]))>1e-6
    error('FaultMotion:Nonconvergence','Terminal baseline constraints were not met.');
end
end
