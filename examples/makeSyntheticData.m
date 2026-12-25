% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function makeSyntheticData(destination)
% Build a small, artificial input set for interface testing.
% Call with a NEW folder. No observed accelerograms are used.
if nargin ~= 1 || isfolder(destination) || isfile(destination)
    error('Supply the path of a new, empty destination.');
end
mkdir(destination);
db = fullfile(destination,'EMS_ChiChi88_matfile');
mkdir(db);
dt = 0.01;
t = (0:dt:32)';
Infor1 = struct('SAMPLING_INTERVAL_S',sprintf('%.8f',dt));
metadata = {'matfile','Station_Code','Event_Name','DT','Input_Type'};
for k = 1:3
    id = sprintf('SYN%02d',k);
    fn = [id '.mat'];
    % A displacement step and two tapered harmonic packets. Differentiate
    % twice using backward differences to match the app's cumsum convention.
    c = 10 + 0.65*k;
    step = (1 + tanh((t-c)/1.2))/2;
    f = 0.95 + 0.32*k;
    wave = sin(2*pi*f*(t-c)).*exp(-((t-c)/2.6).^2) + ...
        0.1*cos(2*pi*2.3*f*(t-c)).*exp(-((t-c-2)/2.4).^2);
    packet = diff([0;0;wave],2)/dt^2;
    packet = packet./max(abs(packet));
    ramp = diff([0;0;step],2)/dt^2;
    a = (-1)^(k-1)*(42+4*k)*ramp + (265+12*k)*packet;
    b = (35+4*k)*ramp - (255+8*k)*circshift(packet,35);
    ACC_PN_eBASCO = [a,b];
    ACC_eBASCO = [b,a];
    save(fullfile(db,fn),'Infor1','ACC_PN_eBASCO','ACC_eBASCO','-v7');
    metadata(end+1,:) = {fn,id,'Artificial test signal',dt,'Synthetic'};
end
writecell(metadata,fullfile(destination,'GMPD_flatfile_Software.xlsx'),'Sheet','PD1');
end
