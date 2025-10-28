% This file replicates creates Figure 10, which is based on Figure 1 of Roussanov et al. (2021)
% It ranks funds into deciles based on predicted alpha computed according to
% different methods and then computes the mean net skill and mean size of funds in each decile.
% Net skill is gross skill net of the expense ratio, where gross skill is computed using the method of Zhu (2018)
% Finally, it compares the mean actual size of each decile to the mean equilibrium size consistent with Berk and Green given net skill.

clear

T = readtable('data_for_Figure10', 'Delimiter', ',');

Data = table2array(T);
T.Properties.VariableNames;
varname=ans;

year=T.year;
actual_q=T.L1_log_tna_2015;


%quantiles

q=[0:10:100];


% Variables containing predicted alpha
variables_alpha=[T.ols T.enet T.xgb T.rf];

% Net skill
zhu_net_skill=T.zhu_net_skill*100;


% Compute percentiles per year and predicted alpha

 allyears=[1991:1:2020];
 
 % 


for varind =1:4
    
  % select variable
    
 var_alpha=variables_alpha(:,varind)*100;
     

decile1=NaN;
decile2=NaN;
decile3=NaN;
decile4=NaN;
decile5=NaN;
decile6=NaN;
decile7=NaN;
decile8=NaN;
decile9=NaN;
decile10=NaN;

size1=NaN;
size2=NaN;
size3=NaN;
size4=NaN;
size5=NaN;
size6=NaN;
size7=NaN;
size8=NaN;
size9=NaN;
size10=NaN;


zhu1=NaN;
zhu2=NaN;
zhu3=NaN;
zhu4=NaN;
zhu5=NaN;
zhu6=NaN;
zhu7=NaN;
zhu8=NaN;
zhu9=NaN;
zhu10=NaN;
 
  

    
 
    for yy=1:length(allyears)
     
    % select year
         
    idyy = year == allyears(yy);
    p = prctile(var_alpha(idyy),q');
    

   
         
    idx1 = var_alpha >=p(1) & var_alpha <p(2)  & year == allyears(yy);
    decile1 = [decile1  ;  var_alpha(idx1)];
    size1 = [size1  ;  actual_q(idx1)];
    zhu1 = [zhu1  ;  zhu_net_skill(idx1)];
    
    
   idx2 = var_alpha >=p(2) & var_alpha <p(3)  & year == allyears(yy);
   decile2= [decile2 ; var_alpha(idx2)];
   size2 = [size2  ;  actual_q(idx2)];
   zhu2 = [zhu2  ;  zhu_net_skill(idx2)];
    
    
    idx3 = var_alpha >=p(3) & var_alpha <p(4)  & year == allyears(yy);
    decile3= [decile3 ; var_alpha(idx3)];
    size3 = [size3 ;  actual_q(idx3)];
    zhu3 = [zhu3 ;  zhu_net_skill(idx3)];
    
    idx4 = var_alpha >=p(4) & var_alpha <p(5)  & year == allyears(yy);
    decile4 = [decile4 ; var_alpha(idx4)];
    size4 = [size4  ;  actual_q(idx4)];
    zhu4 = [zhu4  ;  zhu_net_skill(idx4)];
    
    idx5 = var_alpha >=p(5) & var_alpha <p(6)  & year == allyears(yy);
    decile5 = [decile5 ; var_alpha(idx5)];
    size5 = [size5  ;  actual_q(idx5)];
     zhu5 = [zhu5  ;  zhu_net_skill(idx5)];
    
    idx6 = var_alpha >=p(6) & var_alpha <p(7)  & year == allyears(yy);
     decile6= [decile6 ; var_alpha(idx6)];
     size6 = [size6  ;  actual_q(idx6)];
     zhu6 = [zhu6  ;  zhu_net_skill(idx6)];
    
    
    idx7 = var_alpha >=p(7) & var_alpha <p(8)  & year == allyears(yy);
    decile7= [decile7 ; var_alpha(idx7)];
    size7 = [size7  ;  actual_q(idx7)];
    zhu7 = [zhu7  ;  zhu_net_skill(idx7)];
    
    idx8 = var_alpha >=p(8) & var_alpha <p(9)  & year == allyears(yy);
    decile8 = [decile8 ; var_alpha(idx8)];
    size8 = [size8  ;  actual_q(idx8)];
    zhu8 = [zhu8  ;  zhu_net_skill(idx8)];
    
    idx9 = var_alpha >=p(9) & var_alpha <p(10)  & year == allyears(yy);
    decile9 = [decile9 ; var_alpha(idx9)];
    size9 = [size9  ;  actual_q(idx9)];
     zhu9 = [zhu9  ;  zhu_net_skill(idx9)];
    
    idx10 = var_alpha >=p(10)  & year == allyears(yy);
    decile10 = [decile10 ; var_alpha(idx10)];
    size10 = [size10  ;  actual_q(idx10)];
    zhu10 = [zhu10  ;  zhu_net_skill(idx10)];
    

  
    end

 
 mean_actual_q(1:10,varind)=[nanmean(size1) ; nanmean(size2) ; nanmean(size3) ;nanmean(size4) ;nanmean(size5) ;nanmean(size6) ;nanmean(size7) ;nanmean(size8) ;nanmean(size9) ;nanmean(size10) ];
 mean_zhu_skill(1:10,varind)=[nanmean(zhu1) ; nanmean(zhu2) ; nanmean(zhu3) ;nanmean(zhu4) ;nanmean(zhu5) ;nanmean(zhu6) ;nanmean(zhu7) ;nanmean(zhu8) ;nanmean(zhu9) ;nanmean(zhu10) ];


  
 
end
 
 

 maxmax_netskill=max(max(mean_zhu_skill));
 minmin_netskill=min(min(mean_zhu_skill));
 
 x_axis=[minmin_netskill:(maxmax_netskill-minmin_netskill)/20:maxmax_netskill];
 y_axis=(x_axis/100)/0.0048; 
 y_axisusd=exp((x_axis/100)/0.0048); 
 
 
 % FIGURE 10

   
 graph=figure('Position', [100 100 1200 890]);
 plot(x_axis,y_axis,'k-',mean_zhu_skill(:,1),mean_actual_q(:,1),'*-',mean_zhu_skill(:,2),mean_actual_q(:,2) ,'square-',mean_zhu_skill(:,3),mean_actual_q(:,3),'+-',mean_zhu_skill(:,4),mean_actual_q(:,4),'diamond-','LineWidth', 3,'MarkerSize',10)
    
 
 
legend('BG', 'OLS','ENET', 'GB','RF','Location','southeast')
xlim([-1 5.5])
ylim([4.5 7.5])
xlabel('Mean net skill (in %)','FontSize',15)
ylabel('Mean log size','FontSize',15)
 
set(graph,'Units','Inches');
pos = get(graph,'Position');
set(graph,'PaperPositionMode','Auto','PaperUnits','Inches','PaperSize',[pos(3), pos(4)])
 
ax=gca;
ax.FontSize = 15

grid on
 
print('Figure10(fakedata)','-dpdf')
 
 
 
  
 