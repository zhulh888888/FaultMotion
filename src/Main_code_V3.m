% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

clc;clear;


loading_mode=input('Loading mode (1: Simultaneous, 2: Fault-First): ','s');
SF_process=input('Scaling (1: None, 2: PGA, 3: PGA-PD): ','s');

Component=input('Component (EW, NS, FP, FN): ','s');
Cutoff_fre=input('Low-pass cutoff (Hz): ');
Record_Number=input('Record count: ');

PGAtar=input('Target PGA (gal): ');
PDtar=input('Target residual displacement (cm): ');

if PGAtar==999
    I=input('Seismic intensity: ');
    if I==6
        PGAtar=0.05*1000;
    elseif I==7
        PGAtar=0.1*1000;
    elseif I==7.5
        PGAtar=0.15*1000;
    elseif I==8
        PGAtar=0.2*1000;
    elseif I==8.5
        PGAtar=0.3*1000;
    elseif I==9
        PGAtar=0.4*1000;
    end
    PGAtar=PGAtar*1.5;
end

if PDtar==999
    Mwmax=input('Potential moment magnitude: ');
    FM=input('Fault type [Strike, Dip, Oblique, Unknown]: ','s');
    if strcmp(FM,'Strike')
        alpha=0.87;beta=-5.83;
    elseif strcmp(FM,'Dip')
        alpha=0.86;beta=-5.60;
    elseif strcmp(FM,'Oblique')
        alpha=0.71;beta=-4.58;
    elseif strcmp(FM,'Unknown')
        alpha=0.82;beta=-5.40;
    end
    PDtar=power(10,alpha*Mwmax+beta)*100;
end
%%
%%

modes={'Simultaneous','Fault-First'}; methods={'No Scaling','Single Scaling','Double Scaling'};
if ismember(loading_mode,{'1','2'}),loading_mode=modes{str2double(loading_mode)};end
if ismember(SF_process,{'1','2','3'}),SF_process=methods{str2double(SF_process)};end
if ~any(strcmp(loading_mode,modes)) || ~any(strcmp(SF_process,methods)),error('Invalid loading mode or scaling method.');end
appRoot=fileparts(mfilename('fullpath'));
folderPath = fullfile(appRoot,'EMS_ChiChi88_matfile');

fileList = dir(fullfile(folderPath, '*.mat'));

filePath_flatfile = fullfile(appRoot,'GMPD_flatfile_Software.xlsx');
outputFolder=FaultMotionOutputFolder(appRoot,[loading_mode '-' SF_process '-' Component]);
if ~isfolder(outputFolder), mkdir(outputFolder); end

flatfile = readcell(filePath_flatfile);

for i=1:length(fileList)

    fullFileName=fullfile(folderPath, fileList(i).name);
    [~, baseFileName, ~] = fileparts(fileList(i).name);
    %% -EW  -NS  -FP  -FN
    NAM=[baseFileName,'-',Component];
    load(fullFileName)
    if isfield(load(fullFileName), 'Infor')
        dt=cell2mat(Infor{8,2});
    elseif isfield(load(fullFileName), 'Infor1')
        dt=str2num(Infor1.SAMPLING_INTERVAL_S);
    end

    if strcmp(Component,'EW')
        ACC_Comp=ACC_eBASCO(:,1);
    elseif strcmp(Component,'NS')
        ACC_Comp=ACC_eBASCO(:,2);
    elseif strcmp(Component,'FP')
        ACC_Comp=ACC_PN_eBASCO(:,1);
    elseif strcmp(Component,'FN')
        ACC_Comp=ACC_PN_eBASCO(:,2);
    end

    if Cutoff_fre~=999
        [~,Data,~,~]=Filt(ACC_Comp,dt,'butter','low',4,Cutoff_fre,'off','off');
    else
        Data=ACC_Comp;
    end

    if strcmp(SF_process,'No Scaling')
        ACC=Data;
    elseif strcmp(SF_process,'Single Scaling') || strcmp(SF_process,'Double Scaling')
        ACC=Data.*(PGAtar/max(abs(Data)));
    end

    [Ff_PD,FAS_PD]=Fourier(ACC,dt);

    VEL=cumsum(ACC)*dt;
    DIS=cumsum(VEL)*dt;

    PGA=max(abs(ACC));
    PGV=max(abs(VEL));
    PGD=max(abs(DIS));
    PD=FaultMotionPD(DIS,dt);
    Error(i)=0.5*abs(abs(PGA)-PGAtar)/PGAtar+0.5*abs(abs(PD)-PDtar)/PDtar;
end

Error_location=[1:length(Error); Error]';
sorted_err = sortrows(Error_location, 2);

for j=1:Record_Number

    fullFileName=fullfile(folderPath, fileList(sorted_err(j)).name);
    Record_matfile=fileList(sorted_err(j)).name;
    [~, baseFileName, ~] = fileparts(fileList(sorted_err(j)).name);
    %% -EW  -NS  -FP  -FN
    NAM=[baseFileName,'-',Component,'-Rank','-',num2str(j)];
    load(fullFileName)
    if isfield(load(fullFileName), 'Infor')
        dt=cell2mat(Infor{8,2});
    elseif isfield(load(fullFileName), 'Infor1')
        dt=str2num(Infor1.SAMPLING_INTERVAL_S);
    end

    if strcmp(Component,'EW')
        ACC_Comp=ACC_eBASCO(:,1);
    elseif strcmp(Component,'NS')
        ACC_Comp=ACC_eBASCO(:,2);
    elseif strcmp(Component,'FP')
        ACC_Comp=ACC_PN_eBASCO(:,1);
    elseif strcmp(Component,'FN')
        ACC_Comp=ACC_PN_eBASCO(:,2);
    end

    if Cutoff_fre~=999
        [~,Data,~,~]=Filt(ACC_Comp,dt,'butter','low',4,Cutoff_fre,'off','off');
        ACC_raw=Data;
        VEL_raw=cumsum(ACC_raw)*dt;
        DIS_raw=cumsum(VEL_raw)*dt;
    else
        Data=ACC_Comp;
        ACC_raw=Data;
        VEL_raw=cumsum(ACC_raw)*dt;
        DIS_raw=cumsum(VEL_raw)*dt;
    end

    if strcmp(SF_process,'No Scaling')
        ACC=Data;
        SF=1;
    elseif strcmp(SF_process,'Single Scaling')
        ACC=Data.*(PGAtar/max(abs(Data)));
        SF=PGAtar/max(abs(Data));
    elseif strcmp(SF_process,'Double Scaling')
        ACC=Data.*(PGAtar/max(abs(Data)));
        SF=PGAtar/max(abs(Data));
        if max(abs(ACC))>=50
            VEL1=cumsum(ACC)*dt;
            DIS1=cumsum(VEL1)*dt;
            [~,idx_PGD] = max(abs(DIS1));
            if DIS1(idx_PGD)>=0
                [ACC,~,~,t1,t2,t3,t4]=Lin(ACC,dt,PDtar,0);
            elseif DIS1(idx_PGD)<0
                [ACC,~,~,t1,t2,t3,t4]=Lin(ACC,dt,-PDtar,0);
            end   
        end

    end

    [Ff_PD,FAS_PD]=Fourier(ACC,dt);

    VEL=cumsum(ACC)*dt;
    DIS=cumsum(VEL)*dt;

    PGA=max(abs(ACC));
    PGV=max(abs(VEL));
    PGD=max(abs(DIS));
    PD=FaultMotionPD(DIS,dt);


    if abs(PGA)>=0.5*PGAtar && abs(PGA)<=2*PGAtar  && abs(PD)>=0.5*PDtar && abs(PD)<=2*PDtar
        if strcmp(loading_mode,'Simultaneous')
            Time=(0:dt:(length(ACC)-1)*dt)';
            loading_mode_1_plot(Ff_PD,FAS_PD,Time,dt,ACC,VEL,DIS,ACC_raw,VEL_raw,DIS_raw,NAM,SF,Record_matfile,filePath_flatfile);
        elseif strcmp(loading_mode,'Fault-First')


            [Time,ACC22,VEL22,DIS22]=Filt(ACC,dt,'butter','high',4,0.05,'off','off');
            [Time,ACC2,VEL2,DIS2]=FaultMotionQuake(ACC22,dt);

            [Ff_NOPD,FAS_NOPD]=Fourier(ACC2,dt);
            loading_mode_2_plot(Ff_PD,FAS_PD,Ff_NOPD,FAS_NOPD,Time,dt,ACC,VEL,DIS,ACC2,VEL2,DIS2,ACC_raw,VEL_raw,DIS_raw,NAM,SF,Record_matfile,filePath_flatfile);


            [ACC3,VEL3,DIS3]=Stick_slip(PDtar,dt);
            [ACC_Comb,VEL_Comb,DIS_Comb] = FaultMotionJoin(ACC3,VEL3,DIS3,ACC2,VEL2,DIS2);
            Data_Comb_plot(ACC2,VEL2,DIS2,ACC3,VEL3,DIS3,ACC_Comb,VEL_Comb,DIS_Comb,dt,NAM);
        end
    end
end



