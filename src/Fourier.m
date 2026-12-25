% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function [Frequency,FourierAmplitude]=Fourier(data,dt)
%%%%%%%%%%%%%%%%%%%%%%% FOURIER AMPLITUDE SPECTRUM %%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Input %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%    data: Ground motion record acceleration matrix or column vector
%    dt: Time interval of record
%    unit: m/s^2; s
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% Output %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%    Frequency: A vector of frequency
%    FourierAmplitude: Spectrum value of Fourier amplitude
%    unit: Hz; m/s
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
Acceleration=reshape(data',size(data,1)*size(data,2),1);
SamplingFrequency=1/dt;
n=2^nextpow2(length(Acceleration));
TimeHistory=[Acceleration;zeros(n-length(Acceleration),1)];
y=abs(fft(TimeHistory,n)/SamplingFrequency);
Frequency=(SamplingFrequency/n:SamplingFrequency/n:n/2*SamplingFrequency/n)';
FourierAmplitude=y(2:n/2+1);
end