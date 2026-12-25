% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function []=loading_mode_2_plot(Ff_PD,FAS_PD,Ff_NOPD,FAS_NOPD,Time,dt,ACC,VEL,DIS,ACC2,VEL2,DIS2,ACC_raw,VEL_raw,DIS_raw,NAM,SF,Record_matfile,filePath_flatfile)

try

    savePath = evalin('base', 'outputFolder');
catch

    savePath = pwd;
    fprintf('Output folder not set. Using %s\n', savePath);
end


fig_FAS=figure;
H1=semilogx(Ff_PD,FAS_PD,'-','linewidth',1.8,'color','r','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=semilogx(Ff_NOPD,FAS_NOPD,':','linewidth',1.8,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
axis([0.01 20 0 ceil(max(abs(FAS_PD))/100) * 100]);
set(gca,'xTick',[0.01,0.1,1,5,10,35]);
set(gca,'yTick',0:ceil(max(abs(FAS_PD))/100)*20:ceil(max(abs(FAS_PD))/100)*100);
xlabel('\fontname{Times New Roman}Frequency \fontname{Times New Roman}(Hz)','fontsize',15)
ylabel('\fontname{Times New Roman}Fourier amplitude \fontname{Times New Roman}(cm/s)','FontSize',15)
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
title(NAM,'FontSize',10);
set(gca,'xminortick','on');
legend([H1,H2],'\fontname{Times New Roman}Ground motion with residual displacement','\fontname{Times New Roman}Ground motion without residual displacement','FontSize',15,'Location', 'best')
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',20)
Width=30;Height=18;
ScreenSize=32;
ScreenSizeInCM=ScreenSize*2.45;
scrsz = get(0,'ScreenSize');
ScreenWidth=ScreenSizeInCM/sqrt(1+(scrsz(4)/scrsz(3))^2);
ScreenHeight=ScreenWidth*scrsz(4)/scrsz(3);
WidthRatio=Width/ScreenWidth;
HeightRatio=Height/ScreenHeight;
set(gcf,'Unit','Normalized','Position',[0.1 0.1 WidthRatio HeightRatio]);

h1=gcf;
saveas(h1,fullfile(savePath,[NAM,'_Comparison_FAS.jpg']));
close(fig_FAS)

%% ================================================================= %%
%% ================================================================= %%
%% ================================================================= %%
%% ================================================================= %%
fig_Data=figure;
pos = zeros(3,4); % [left bottom width height]
pos(:,3) = 0.85;pos(:,4) = 0.26;
pos([1 2 3],1) = 0.13;%left
pos(1,2) = 0.68;%bottom
pos(2,2) = 0.39;%bottom
pos(3,2) = 0.1;%bottom
%%
subplot('Position',pos(1,:))
H1=plot(Time,ACC,'-','linewidth',2,'color','r','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(Time,ACC2,'-.','linewidth',2,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
axis([0 dt*length(ACC) -1.2*max(abs(ACC)) 1.2*max(abs(ACC))]);
ylabel('\fontname{Times New Roman}Acceleration \fontname{Times New Roman}(cm/s^2)','FontSize',15)
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca, 'XTickLabel', []);
title(NAM,'FontSize',10);
legend([H1,H2],['\fontname{Times New Roman}PGA=',num2str(round(max(abs(ACC)))),'\fontname{Times New Roman}cm/s^2'],['\fontname{Times New Roman}PGA=',num2str(round(max(abs(ACC2)))),'\fontname{Times New Roman}cm/s^2'],'FontSize',20);
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',20);
hold on
subplot('Position',pos(2,:))
H1=plot(Time,VEL,'-','linewidth',2,'color','r', 'MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(Time,VEL2,'-.','linewidth',2,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
axis([0 dt*length(VEL) -1.2*max(abs(VEL)) 1.2*max(abs(VEL))]);
ylabel('\fontname{Times New Roman}Velocity \fontname{Times New Roman}(cm/s)','FontSize',15)
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca, 'XTickLabel', []);
legend([H1,H2],['\fontname{Times New Roman}PGV=',num2str(round(max(abs(VEL)))),'\fontname{Times New Roman}cm/s'],['\fontname{Times New Roman}PGV=',num2str(round(max(abs(VEL2)))),'\fontname{Times New Roman}cm/s'],'FontSize',20);
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',20);
hold on
subplot('Position',pos(3,:))
H1=plot(Time,DIS,'-','linewidth',2,'color','r','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(Time,DIS2,'-.','linewidth',2,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
axis([0 dt*length(DIS) -1.5*max(abs(DIS)) 1.5*max(abs(DIS))]);
ylabel('\fontname{Times New Roman}Displacement \fontname{Times New Roman}(cm)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(sec)','FontSize',15)
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
legend([H1,H2],['\fontname{Times New Roman}PGD=',num2str(round(max(abs(DIS)))),'\fontname{Times New Roman}cm,','\fontname{Times New Roman}  PD=',num2str(abs(round(FaultMotionPD(DIS,dt)))),'\fontname{Times New Roman}cm']...
    ,['\fontname{Times New Roman}PGD=',num2str(round(max(abs(DIS2)))),'\fontname{Times New Roman}cm,','\fontname{Times New Roman}  PD=0','\fontname{Times New Roman}cm'],'FontSize',20);
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',20);
Width=35;Height=30;
ScreenSize=32;
ScreenSizeInCM=ScreenSize*2.45;
scrsz = get(0,'ScreenSize');
ScreenWidth=ScreenSizeInCM/sqrt(1+(scrsz(4)/scrsz(3))^2);
ScreenHeight=ScreenWidth*scrsz(4)/scrsz(3);
WidthRatio=Width/ScreenWidth;
HeightRatio=Height/ScreenHeight;
set(gcf,'Unit','Normalized','Position',[0.1 0.1 WidthRatio HeightRatio]);

h1=gcf;
saveas(h1,fullfile(savePath,[NAM,'-Comparison.jpg']));
close(fig_Data)


flatfile = readcell(filePath_flatfile);
flatfile_cell = cellfun(@(x) char(x), flatfile(2:end,1), 'UniformOutput',false);
Record_cell = cellstr(Record_matfile);
[~, row_indices] = ismember(Record_cell, flatfile_cell);

ColNames = [cellstr(flatfile(1,2:end)) 'SF'];
data = array2table([flatfile(row_indices+1,2:end) SF], 'VariableNames', ColNames);
writetable(data,fullfile(savePath,[NAM,'-MotionSummary.xlsx']),'Sheet', 'Record Summary');

Columns={'Time(s)','[With PD] ACC(cm/s^2)','[With PD] VEL(cm/s)','[With PD] DIS(cm)','[Without PD] ACC(cm/s^2)','[Without PD] VEL(cm/s)','[Without PD] DIS(cm)'};
data=table(Time,ACC,VEL,DIS,ACC2,VEL2,DIS2,'VariableNames',Columns);
writetable(data,fullfile(savePath,[NAM,'-Comparison.xlsx']),'Sheet', 'Time Histories');

Columns={'Frequency(Hz)','[With PD] FAS(cm/s)','[Without PD] FAS(cm/s)'};
data=table(Ff_PD,FAS_PD,FAS_NOPD,'VariableNames',Columns);
writetable(data,fullfile(savePath,[NAM,'-Comparison.xlsx']),'Sheet', 'Fourier Amplitude Spectrum');

Columns={'Time(s)','ACC_raw(cm/s^2)','VEL_raw(cm/s)','DIS_raw(cm)'};
data=table(Time,ACC_raw,VEL_raw,DIS_raw,'VariableNames',Columns);
writetable(data,fullfile(savePath,[NAM,'-MotionSummary.xlsx']),'Sheet', 'Original Record');

end