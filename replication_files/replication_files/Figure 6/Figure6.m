% Figure 6: Dependence plots using SHAP values for Gradient Boosting
% INTERACTION EFFECTS

clear

Tchar = readtable('characteristics.txt', 'Delimiter', ',');
Tshap = readtable('shap_values_GB.txt', 'Delimiter', ',');


% Characteristic names
Tchar.Properties.VariableNames{2} = 'alpha intercept t-stat';
Tchar.Properties.VariableNames{10} = 'value added';
Tchar.Properties.VariableNames{11} = 'market beta t-stat';
Tchar.Properties.VariableNames{17} = 'R-squared';

% Characteristic indexes 

characteristicsx =[ 2 10]; % x-axis
characteristicsz =[ 11 17]; % interaction variable

% Loop along characteristicsx

for char_indx =1:2

% select characteristic x
varx=characteristicsx(char_indx);

for char_indz =1:2

    
% select characteristic z    
varz=characteristicsz(char_indz);


Datachar = table2array(Tchar);
Datashap = table2array(Tshap);


Datachar=Datachar(:,2:end);

x=Datachar(:,varx);  % Variable on the x-axis
z=Datachar(:,varz); % Variable for interaction
y=Datashap(:,varx); % shap values for x
Tchar.Properties.VariableNames;
varnamex=ans(varx)
varnamez=ans(varz)

% number of observations
n = length(x);



% Tails to be ignored (in %)
if varx==2
    qx=1; % alpha intercept t-stat 
elseif varx==17
    qx=2.5;  % R2
elseif varx == 10
    qx=10; % value added
elseif varx == 11
    qx=.5; % market beta t-stat
end


pminx = prctile(x,qx);
pmaxx = prctile(x, 100-qx);




% Number of bins of x
nx=30;


% Interval length
hx = (pmaxx-pminx)/nx;


% Limits of each interval
x_new=[pminx+hx/2:hx:pmaxx];


% Values of z (quantiles)

qz=[0:10:100];

for j=1:length(qz)
        
    pz(j)= prctile(z,qz(j));
    
end



% pre-allocate space for predictions (mean SHAP values)
y_hat = zeros(length(x_new), length(pz)-1);

% loop over x_new and pz to make predictions
for i = 1:length(x_new)
    
    for k=2:length(pz)
    
    idx = x >= x_new(i)-hx/2 & x <= x_new(i)+hx/2 & z>=pz(k-1) & z <= pz(k);
    
    kminus1=k-1;
    
    y_hat(i,kminus1) = sum(y(idx))/sum(idx);
    
    end
end

graph=figure('Position', [100 100 1800 1335]);

graphshap = plot(x,y,'c.','color',[0.62,0.78,0.69])
set(graphshap, 'HandleVisibility', 'off');

hold on




for line=1:length(qz)-1
    plot(x_new,y_hat(:,line),'LineWidth', 2.5,'color',  [qz(line)/100+0.1 0 1-qz(line)/100-0.09999], 'DisplayName',['Decile ' num2str(line)]) % ' of ' varnamez{1}])
          
end
hold off


 set(graph,'Units','Inches');
pos = get(graph,'Position');
set(graph,'PaperPositionMode','Auto','PaperUnits','Inches','PaperSize',[pos(3), pos(4)])

xlabel([varnamex],'FontSize',22.5)
 ylabel('SHAP values','FontSize',22.5)

leg = legend('show', 'Location', 'south east');


ax=gca;
ax.FontSize = 22.5


%  PRINT FIGURE


if varx == 2 & varz==11    
xlim([pminx-hx pmaxx+hx])
ylim([-0.1 0.05])
title(leg,[varnamez{1} ':'])
print('Figure6_Interaction_alphaintercepttstat_marketbetatstat_GB','-opengl','-dpdf','-r0')


elseif varx == 2 & varz==17    
  xlim([pminx-hx pmaxx+hx])
ylim([-0.1 0.05])  
title(leg,[varnamez{1} ':'])
print('Figure6_Interaction_alphaintercepttstat_R2_GB','-opengl','-dpdf','-r0')


elseif  varx == 10 & varz==11
xlim([-0.2 0.2])
ylim([-0.035 0.035])
title(leg,[varnamez{1} ':'])
print('Figure6_Interaction_valueadded_marketbetatstat_GB','-opengl','-dpdf','-r0')

elseif  varx == 10 & varz==17
    xlim([-0.2 0.2])
ylim([-0.035 0.035])
title(leg,[varnamez{1} ':'])
print('Figure6_Interaction_valueadded_R2_GB','-opengl','-dpdf','-r0')


end

close all

end
end

