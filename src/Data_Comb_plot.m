% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function []=Data_Comb_plot(ACC2,VEL2,DIS2,ACC3,VEL3,DIS3,ACC_Comb,VEL_Comb,DIS_Comb,dt,NAM)


try

    savePath = evalin('base', 'outputFolder');
catch

    savePath = pwd;
    fprintf('Output folder not set. Using %s\n', savePath);
end

t= (0:dt:(length(ACC_Comb)-1)*dt)';

%% ==================================================== %%

N_ACC2 = length(ACC2);
max_display_length = 2 * N_ACC2;
max_display_length = min(max_display_length, length(ACC_Comb));


if max_display_length < length(ACC_Comb)
    cut_points = length(ACC_Comb) - max_display_length;
    t_display = t(cut_points+1:end);
    ACC_Comb_display = ACC_Comb(cut_points+1:end);
    VEL_Comb_display = VEL_Comb(cut_points+1:end);
    DIS_Comb_display = DIS_Comb(cut_points+1:end);


    ACC3_display = ACC3(cut_points+1:end);
    VEL3_display = VEL3(cut_points+1:end);
    DIS3_display = DIS3(cut_points+1:end);
    t_3 = t_display(1:length(ACC3_display));


else
    t_display = t;
    ACC_Comb_display = ACC_Comb;
    VEL_Comb_display = VEL_Comb;
    DIS_Comb_display = DIS_Comb;


    ACC3_display = ACC3;
    VEL3_display = VEL3;
    DIS3_display = DIS3;
    t_3 = t_display(1:length(ACC3_display));


end


ACC2_display = ACC2;
VEL2_display = VEL2;
DIS2_display = DIS2;
N_ACC2=length(ACC2);
t_2 = t_display(end-N_ACC2+1:end);


%% ========================================= %%

fig_Data=figure;
pos = zeros(3,3); % [left bottom width height]
pos(:,3) = 0.8;pos(:,4) = 0.21;
pos([1 2 3],1) = 0.15;%left
pos(1,2) = 0.73;%bottom
pos(2,2) = 0.42;%bottom
pos(3,2) = 0.1;%bottom
i=1;
%% ==================================================== %%
subplot('Position',pos(1,:))
H1=plot(t_display, ACC_Comb_display,'-','linewidth',1.5,'color','k','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(t_3,  ACC3_display ,'-','linewidth',1.5,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H3=plot(t_2,ACC2_display,'-','linewidth',1.5,'color','r','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
legend([H2,H3],['\fontname{Times New Roman}PGA #1=',num2str(round(max(abs(ACC3)), 2))],['\fontname{Times New Roman}PGA #2=',num2str(round(max(abs(ACC2)), 2))],'FontSize',16,'Location','southwest');
ylabel('\fontname{Times New Roman}Acceleration \fontname{Times New Roman}(cm/s^2)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(s)','FontSize',15)
axis([t_display(1) t_display(end) -1.2*max(abs(ACC_Comb)) 1.2*max(abs(ACC_Comb))]);
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',18)
title(NAM,'FontName','Times New Roman','fontsize',16);

%% ==================================================== %%
subplot('Position',pos(2,:))
H1=plot(t_display, VEL_Comb_display,'-','linewidth',1.5,'color','k','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(t_3,  VEL3_display ,'-','linewidth',1.5,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H3=plot(t_2,VEL2_display+VEL3_display(end),'-','linewidth',1.5,'color','r','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
legend([H2,H3],['\fontname{Times New Roman}PGV #1=',num2str(round(max(abs(VEL3)), 2))],['\fontname{Times New Roman}PGV #2=',num2str(round(max(abs(VEL_Comb)), 2))],'FontSize',16,'Location','southwest');
ylabel('\fontname{Times New Roman}Velocity \fontname{Times New Roman}(cm/s)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(s)','FontSize',15)
axis([t_display(1) t_display(end) -1.2*max(abs(VEL_Comb)) 1.2*max(abs(VEL_Comb))]);
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',18)
%% ==================================================== %%
subplot('Position',pos(3,:))
H1=plot(t_display, DIS_Comb_display,'-','linewidth',1.5,'color','k','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(t_3,  DIS3_display ,'-','linewidth',1.5,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H3=plot(t_2,DIS2_display+DIS3_display(end),'-','linewidth',1.5,'color','r','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
legend([H2,H3],['\fontname{Times New Roman}PGD #1=',num2str(round(max(abs(DIS3)), 2)),'\fontname{Times New Roman}  PD=',num2str(round(max(abs(DIS3(end))), 2))],['\fontname{Times New Roman}PGD #2=',num2str(round(max(abs(DIS_Comb)), 2)),'\fontname{Times New Roman}  PD=',num2str(round(mean(DIS_Comb(end,1)),2))],'FontSize',16,'Location','best');
ylabel('\fontname{Times New Roman}Displacement \fontname{Times New Roman}(cm)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(s)','FontSize',15)
axis([t_display(1) t_display(end) -1.2*max(abs(DIS_Comb)) 1.2*max(abs(DIS_Comb))]);
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',18)

%% ==================================================== %%
Width=28;Height=30;
ScreenSize=32;
ScreenSizeInCM=ScreenSize*2.45;
scrsz = get(0,'ScreenSize');
ScreenWidth=ScreenSizeInCM/sqrt(1+(scrsz(4)/scrsz(3))^2);
ScreenHeight=ScreenWidth*scrsz(4)/scrsz(3);
WidthRatio=Width/ScreenWidth;
HeightRatio=Height/ScreenHeight;
set(gcf,'Unit','Normalized','Position',[0.1 0.1 WidthRatio HeightRatio]);


h1=gcf;
saveas(h1,fullfile(savePath,[NAM,'-Fault-First.jpg']));
close(fig_Data)


Columns={'Time(s)','ACC(cm/s^2)','VEL(cm/s)','DIS(cm)'};
data=table(t,ACC_Comb,VEL_Comb,DIS_Comb,'VariableNames',Columns);
writetable(data,fullfile(savePath,[NAM,'-Fault-First.xlsx']),'Sheet', 'Time Histories');
end