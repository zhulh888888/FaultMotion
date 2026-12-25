% FaultMotion
% Copyright (C) 2026 Jianghan University
% SPDX-License-Identifier: GPL-3.0-only
% See LICENSE.txt in the repository root for the full license terms.

function []=Stick_slip_action(Dmax,Vel_Dmax,T_total,RF,dt,NAM)
if Dmax/Vel_Dmax>T_total
    error('Dmax/Vel_Dmax must not exceed the duration.');
end
t_sym=T_total-Dmax/Vel_Dmax;
t1    =max(t_sym,0);
t3    =t1;
t2    =T_total-t1-t3;
v_max =Vel_Dmax;
a     =v_max/max(t1,eps);


t   =0:dt:T_total;
acc =zeros(size(t));
vel =zeros(size(t));
dis =zeros(size(t));



if t1>0
    idx1 =t<t1;
    tau  =t(idx1);
    acc(idx1) =a;
    vel(idx1) =a*tau;
    dis(idx1) =0.5*a*tau.^2;
end


if t2>0
    idx2 =(t>=t1) & (t<t1+t2);
    tau  =t(idx2)-t1;
    acc(idx2) =0;
    vel(idx2) =v_max;
    dis(idx2) =0.5*a*t1^2+v_max*tau;
end


if t3 >0
    idx3 =t>=t1+t2;
    tau  =t(idx3)-(t1+t2);
    acc(idx3) =-a;
    vel(idx3) =v_max-a*tau;
    dis(idx3) =0.5*a*t1^2+v_max*t2+v_max*tau-0.5*a*tau.^2;
else
    dis(end)  =Dmax;
    vel(end)  =v_max;
end

ACC = acc';
VEL = vel';
DIS = dis';


Dmax_rf =Dmax*RF;
Vel_Dmax_rf =Vel_Dmax*RF;
if Dmax_rf/Vel_Dmax>T_total
    RFmin =Vel_Dmax* T_total/Dmax;
    error(['RF is too small. Minimum: ', num2str(RFmin), '.']);
end


t_sym = T_total - Dmax_rf/Vel_Dmax_rf;
t1    = max(t_sym,0);
t3    = t1;
t2    = T_total - t1 - t3;
v_max = Vel_Dmax_rf;
a     = v_max / max(t1,eps);


t   = 0:dt:T_total;
acc = zeros(size(t));
vel = zeros(size(t));
dis = zeros(size(t));



if t1 > 0
    idx1      = t < t1;
    tau       = t(idx1);
    acc(idx1) = a;
    vel(idx1) = a * tau;
    dis(idx1) = 0.5 * a * tau.^2;
end


if t2 > 0
    idx2      = (t >= t1) & (t < t1+t2);
    tau       = t(idx2) - t1;
    acc(idx2) = 0;
    vel(idx2) = v_max;
    dis(idx2) = 0.5*a*t1^2 + v_max*tau;
end


if t3 > 0
    idx3      = t >= t1+t2;
    tau       = t(idx3) - (t1+t2);
    acc(idx3) = -a;
    vel(idx3) = v_max - a*tau;
    dis(idx3) = 0.5*a*t1^2 + v_max*t2 + v_max*tau - 0.5*a*tau.^2;
else

    dis(end)  = Dmax_rf;
    vel(end)  = 0;
end

ACC2 = acc';
VEL2 = vel';
DIS2 = dis';


tbl_para = table(t', ACC, VEL, DIS, ...
                 'VariableNames', {'t','ACC','VEL','DIS'});

tbl_vert = table(t', ACC2, VEL2, DIS2, ...
                 'VariableNames', {'t','ACC','VEL','DIS'});

fileName = fullfile([pwd filesep], [NAM, '.xlsx']);

writetable(tbl_para, fileName, 'Sheet', 'Parallel to Fault Plane');
writetable(tbl_vert, fileName, 'Sheet', 'Perpendicular to Fault Plane');



fprintf('t1=%.1f s, t3=%.1f s\n',t1,t3);
fprintf('PGV=%.1f mm/s, Final displacement=%.1f mm\n', max(VEL), DIS(end));
fprintf('t1=%.1f s, t3=%.1f s\n',t1,t3);
fprintf('PGV=%.1f mm/s, Final displacement=%.1f mm\n', max(VEL2), DIS2(end));
%% 



figure
Interval=5;
pos = zeros(3,3); % [left bottom width height]
pos(:,3) = 0.8;pos(:,4) = 0.21;
pos([1 2 3],1) = 0.15;%left
pos(1,2) = 0.74;%bottom
pos(2,2) = 0.42;%bottom
pos(3,2) = 0.1;%bottom

%% ==================================================== %%
subplot('Position',pos(1,:))
H1=plot(t,ACC,'-','linewidth',1.5,'color','k','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(t,ACC2,'-','linewidth',1.5,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
ylabel('\fontname{Times New Roman}Acceleration \fontname{Times New Roman}(mm/s^2)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(s)','FontSize',15)
axis([0 T_total -2*max(max(abs(ACC),0.5)) 2*max(max(abs(ACC),0.5))]);
set(gca,'xTick',0:(T_total/Interval):T_total);
set(gca,'yTick',-2*max(max(abs(ACC),0.5)):((2*max(max(abs(ACC),0.5))+2*max(max(abs(ACC),0.5)))/Interval):2*max(max(abs(ACC),0.5)));
text(0.02,0.98,{['\fontname{Times New Roman}PGA=',num2str(round(max(abs(ACC)), 2)),'\fontname{Times New Roman} mm/s^2']},...
     'Units','normalized',...
     'VerticalAlignment','top',...
     'HorizontalAlignment','left',...
     'FontSize',20,'Color', 'k');
text(0.4,0.98,{['\fontname{Times New Roman}PGA=',num2str(round(max(abs(ACC2)), 2)),'\fontname{Times New Roman} mm/s^2']},...
     'Units','normalized',...
     'VerticalAlignment','top',...
     'HorizontalAlignment','left',...
     'FontSize',20,'Color', 'b');
legend([H1,H2],'\fontname{Times New Roman}Parallel to Fault Plane','\fontname{Times New Roman}Perpendicular to Fault Plane','Location','southwest','Orientation','horizontal','NumColumns',2);
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',22)
title(NAM,'FontName','Times New Roman','fontsize',20);

%% ==================================================== %%
subplot('Position',pos(2,:))
H1=plot(t,VEL,'-','linewidth',1.5,'color','k','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(t,VEL2,'-','linewidth',1.5,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
ylabel('\fontname{Times New Roman}Velocity \fontname{Times New Roman}(mm/s)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(s)','FontSize',15)
axis([0 T_total -2*max(abs(VEL)) 2*max(abs(VEL))]);
set(gca,'xTick',0:(T_total/Interval):T_total);
set(gca,'yTick',-2*max(abs(VEL)):((2*max(abs(VEL))+2*max(abs(VEL)))/Interval):2*max(abs(VEL)));
text(0.02,0.25,{['\fontname{Times New Roman}PGV=',num2str(round(max(abs(VEL)), 2)),'\fontname{Times New Roman} mm/s']},...
     'Units','normalized',...
     'VerticalAlignment','top',...
     'HorizontalAlignment','left',...
     'FontSize',20,'Color', 'k');
text(0.4,0.25,{['\fontname{Times New Roman}PGA=',num2str(round(max(abs(VEL2)), 2)),'\fontname{Times New Roman} mm/s']},...
     'Units','normalized',...
     'VerticalAlignment','top',...
     'HorizontalAlignment','left',...
     'FontSize',20,'Color', 'b');
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',22)
%% ==================================================== %%
subplot('Position',pos(3,:))
H1=plot(t,DIS,'-','linewidth',1.5,'color','k','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
hold on
H2=plot(t,DIS2,'-','linewidth',1.5,'color','b','MarkerSize',5,'MarkerFaceColor','w','MarkerEdgeColor','k');
ylabel('\fontname{Times New Roman}Displacement \fontname{Times New Roman}(mm)','FontSize',15)
xlabel('\fontname{Times New Roman}Time \fontname{Times New Roman}(s)','FontSize',15)
axis([0 T_total 0 Dmax]);
set(gca,'xTick',0:(T_total/Interval):T_total);
set(gca,'yTick',0:(Dmax/Interval):Dmax);
text(0.02,0.98,{['\fontname{Times New Roman}PGD=',num2str(round(max(abs(DIS)), 2)),'\fontname{Times New Roman} mm']},...
     'Units','normalized',...
     'VerticalAlignment','top',...
     'HorizontalAlignment','left',...
     'FontSize',20,'Color', 'k');
text(0.4,0.98,{['\fontname{Times New Roman}PGD=',num2str(round(max(abs(DIS2)), 2)),'\fontname{Times New Roman} mm']},...
     'Units','normalized',...
     'VerticalAlignment','top',...
     'HorizontalAlignment','left',...
     'FontSize',20,'Color', 'b');
set(gca,'TickLength',[0.02 0.015],'FontSize',13)
set(gca,'xminortick','on');
set(gca,'LineWidth',1,'FontName','Times New Roman','FontSize',22)

%% ==================================================== %%
Width=29;Height=32;
ScreenSize=32;
ScreenSizeInCM=ScreenSize*2.45;
scrsz = get(0,'ScreenSize');
ScreenWidth=ScreenSizeInCM/sqrt(1+(scrsz(4)/scrsz(3))^2);
ScreenHeight=ScreenWidth*scrsz(4)/scrsz(3);
WidthRatio=Width/ScreenWidth;
HeightRatio=Height/ScreenHeight;
set(gcf,'Unit','Normalized','Position',[0.1 0.1 WidthRatio HeightRatio]);
h1=gcf;
saveas(h1,[[pwd filesep],NAM,'.jpg']);
close all;
return;

end



