% Figure 3: Dependence plots using SHAP values for Gradient Boosting

clear

% Read data on SHAP values and standardized characteristics
Tchar = readtable('characteristics.txt', 'Delimiter', ',');
Tshap = readtable('shap_values_GB.txt', 'Delimiter', ',');



% Characteristic names
Tchar.Properties.VariableNames{2} = 'alpha intercept t-stat';
Tchar.Properties.VariableNames{10} = 'value added';
Tchar.Properties.VariableNames{11} = 'market beta t-stat';
Tchar.Properties.VariableNames{17} = 'R-squared';


Datachar = table2array(Tchar);
Datashap = table2array(Tshap);

Datachar=Datachar(:,2:end);


% Characteristic indexes

characteristics =[ 2 10 11 17];


% Loop along characteristics

for char_ind =1:4
    
     
    

% select characteristic
var=characteristics(char_ind);




x=Datachar(:,var);
y=Datashap(:,var);
Tchar.Properties.VariableNames;
varname=ans(var);



% number of observations
n = length(x);


% Tails not shown in the plot (in %) 
if var==2
    q=1; % alpha intercept t-stat 
elseif var==17
    q=2.5;  % R2
elseif var == 10
    q=10 % value added
elseif var == 11
    q=.5; % market beta t-stat
end



pmin = prctile(x,q);
pmax = prctile(x, 100-q);

% Number of bins
n=30;

% Interval length
h = (pmax-pmin)/n;


x_new=[pmin+h/2:h:pmax];

nbins=length(x_new);


% pre-allocate space for predictions
y_hat = zeros(length(x_new), 1);

% loop over x_new to make predictions
for i = 1:length(x_new)
    
    idx = x >= x_new(i)-h/2 & x <= x_new(i)+h/2;
    
    y_hat(i) = sum(y(idx))/sum(idx);
end

graph=figure('Position', [100 100 1800 1335]);

plot(x,y,'c.','color',[0.62,0.78,0.69])
hold on
plot(x_new,y_hat,'LineWidth', 3,'color', [0.22 0.3 0.22])
hold off

 
set(graph,'Units','Inches');
pos = get(graph,'Position');
set(graph,'PaperPositionMode','Auto','PaperUnits','Inches','PaperSize',[pos(3), pos(4)])

xlabel(varname,'FontSize',22.5)
 ylabel('SHAP values','FontSize',22.5)


ax=gca;
ax.FontSize = 22.5


%  PRINT FIGURE


if var==2
xlim([pmin-h pmax+h])
ylim([-0.1 0.05])
print('Figure3_alphaintercepttstat_GB','-opengl','-dpdf','-r0')

elseif var == 10
xlim([-0.2 0.2])
ylim([-0.035 0.035])
print('Figure3_valueadded_GB','-opengl','-dpdf','-r0')

elseif var == 11
xlim([-2 5])
ylim([-0.1 .15])
print('Figure3_marketbetatstat_GB','-opengl','-dpdf','-r0')

elseif var==17
xlim([-3.5 1])
ylim([-0.09 .09])
print(graph,'Figure3_R2_GB','-opengl','-dpdf','-r0')


end



close all


end

