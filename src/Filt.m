% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function varargout=Filt(data,dt,type,configuration,order,frequency,zpadcond,freqext,ripple)
%%%%%%%%%%%%%%%%%%%%%%%%%%%% WAVE FILTERING %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Input %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%    data: Ground motion record acceleration matrix or column vector
%    dt: Time interval of record
%    type: butter (Butterworth) 
%          cheby1 (Chebyshev Type I) 
%          cheby2 (Chebyshev Type II)
%          bessel (Bessel)
%    configuration: low high bandpass stop
%    order: Positive scaler
%    frequency: One number or one vector contains two elments means for
%               frequency 
%    zpadcond: Adding zero pads to the acceleration time series or not
%              on = adding, off = not adding
%    freqext: 'On' means that the cut-off frequency expands outward by 0.25 
%             times and 'off' means unchanged
%    ripple: Peak-to-peak passband ripple used in cheby1 and cheby2
%    units: m/s^2; s; none; none; order; Hz; none; none; (dB)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Output %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%    t: Time series
%    Acceleration: Acceleration after filtering
%    Velocity: Velocity after filtering
%    Displacement: Displacement after filtering
%    units: m/s^2 m/s; m
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
AccOrg0=reshape(data',size(data,1)*size(data,2),1);
fs=1/dt;
if strcmp(configuration,'low') && (~isscalar(frequency) || ~isfinite(frequency) || frequency<=0 || frequency>=fs/2)
    error('FaultMotion:InvalidCutoff','Low-pass cutoff must be > 0 and < %.9g Hz for dt = %.9g s.',fs/2,dt);
end
if strcmp('on',zpadcond)==1
    if strcmp('low',configuration)==1 || strcmp('high',configuration)==1
        ZpadLength=ceil(1.5*order/frequency(1));
    elseif strcmp('bandpass',configuration)==1 || strcmp('stop',configuration)==1
        ZpadLength=ceil(1.5*(order/2)/frequency(1));
    end
    AccOrg=[zeros(ZpadLength/2/dt,1);AccOrg0;zeros(ZpadLength/2/dt,1)];
    t=(0:dt:(length(AccOrg)-1)*dt)';
elseif strcmp('off',zpadcond)==1
    AccOrg=AccOrg0;
    t=(0:dt:(length(AccOrg)-1)*dt)';
end
if strcmp('on',freqext)==1
    if strcmp('low',configuration)==1
        frequency=frequency/1.25;
    elseif strcmp('high',configuration)==1
        frequency=frequency*1.25;
    elseif strcmp('bandpass',configuration)==1 || strcmp('stop',configuration)==1
        frequency=[frequency(1)/1.25 frequency(2)*1.25];
    end
end
if strcmp('butter',type)==1 && nargin==8
    if strcmp('low',configuration)==1
        [b,a]=butter(order,frequency*2/fs,'low');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('high',configuration)==1
        [b,a]=butter(order,frequency*2/fs,'high');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('bandpass',configuration)==1
        [b,a]=butter(order/2,[frequency(1)*2/fs frequency(2)*2/fs],'bandpass');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('stop',configuration)==1
        [b,a]=butter(order/2,[frequency(1)*2/fs frequency(2)*2/fs],'stop');
        Acceleration=filtfilt(b,a,AccOrg);
    end
elseif strcmp('cheby1',type)==1 && nargin==9
    if strcmp('low',configuration)==1
        [b,a]=cheby1(order,ripple,frequency*2/fs,'low');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('high',configuration)==1
        [b,a]=cheby1(order,ripple,frequency*2/fs,'high');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('bandpass',configuration)==1
        [b,a]=cheby1(order/2,ripple,[frequency(1)*2/fs frequency(2)*2/fs],'bandpass');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('stop',configuration)==1
        [b,a]=cheby1(order/2,ripple,[frequency(1)*2/fs frequency(2)*2/fs],'stop');
        Acceleration=filtfilt(b,a,AccOrg);
    end
elseif strcmp('cheby2',type)==1 && nargin==9
    if strcmp('low',configuration)==1
        [b,a]=cheby2(order,ripple,frequency*2/fs,'low');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('high',configuration)==1
        [b,a]=cheby2(order,ripple,frequency*2/fs,'high');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('bandpass',configuration)==1
        [b,a]=cheby2(order/2,ripple,[frequency(1)*2/fs frequency(2)*2/fs],'bandpass');
        Acceleration=filtfilt(b,a,AccOrg);
    elseif strcmp('stop',configuration)==1
        [b,a]=cheby2(order/2,ripple,[frequency(1)*2/fs frequency(2)*2/fs],'stop');
        Acceleration=filtfilt(b,a,AccOrg);
    end
% elseif strcmp('besself',type)==1
%     if strcmp('low',configuration)==1
%         [b,a]=besself(order,freq,'low');
%         [num,den]=bilinear(b,a,freq);
%         Acceleration=filtfilt(num,den,AccOrg);
%     elseif strcmp('high',configuration)==1
%         [b,a]=besself(order,freq,'high');
%         [num,den]=bilinear(b,a,freq);
%         Acceleration=filtfilt(num,den,AccOrg);
%     elseif strcmp('bandpass',configuration)==1
%         [b,a]=besself(order,[freq(1) freq(2)],'bandpass');
%         [num,den]=bilinear(b,a,[freq(1) freq(2)]);
%         Acceleration=filtfilt(num,den,AccOrg);
%     elseif strcmp('stop',configuration)==1
%         [b,a]=besself(order,[freq(1) freq(2)],'stop');
%         [num,den]=bilinear(b,a,[freq(1) freq(2)]);
%         Acceleration=filtfilt(num,den,AccOrg);
%     end
end
Velocity=zeros(length(Acceleration),1);
Displacement=zeros(length(Acceleration),1);
deltaVelo=zeros(length(Acceleration)-1,1);
deltaDisp=zeros(length(Acceleration)-1,1);
Velocity(1,1)=0;
Displacement(1,1)=0;
for i=2:length(Acceleration)
%     Velocity=cumtrapz(t(1:i),Acceleration(1:i));
%     Displacement=cumtrapz(t(1:i),Velocity(1:i));
    deltaVelo(i-1,1)=(Acceleration(i-1,1)+Acceleration(i,1))*dt/2;
    Velocity(i,1)=Velocity(i-1,1)+deltaVelo(i-1,1);
    deltaDisp(i-1,1)=(Velocity(i-1,1)+Velocity(i,1))*dt/2;
    Displacement(i,1)=Displacement(i-1,1)+deltaDisp(i-1,1);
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