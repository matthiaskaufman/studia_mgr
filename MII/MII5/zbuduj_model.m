% Uruchomic tylko raz, aby utworzyc edytowalny model SLX.
cd(fileparts(mfilename('fullpath')));
run('zadanie.m');
source = 'ModelSilnika_MiI';
model = 'MiI_LAB5_Ciagly';
if isfile([model '.slx'])
    open_system(model);
    return;
end
load_system(source);
load_system('simulink');
if bdIsLoaded(model), close_system(model,0); end
new_system(model);
s = @(n) [model '/' n];
add_block([source '/OBCOWZBUDNY SILNIK PRADU STALEGO'],s('Silnik'),'Position',[850 125 1010 285]);
set_param(s('Silnik/Integrator'),'InitialCondition','Iw0');
set_param(s('Silnik/Integrator1'),'InitialCondition','It0');
set_param(s('Silnik/Integrator2'),'InitialCondition','omega0');
add_block('simulink/Sources/From Workspace',s('omega_ref'),'VariableName','ref_signal','Interpolate','on','SampleTime','0','OutputAfterFinalValue','Holding final value','Position',[25 115 130 145]);
add_block('simulink/Sources/Constant',s('Uw'),'Value','Uw','Position',[755 55 805 85]);
add_block('simulink/Sources/From Workspace',s('M0'),'VariableName','load_signal','Interpolate','on','SampleTime','0','OutputAfterFinalValue','Holding final value','Position',[700 285 805 315]);
add_block('simulink/Math Operations/Sum',s('Uchyb'),'Inputs','+-','Position',[165 115 195 145]);
add_block('simulink/Math Operations/Gain',s('Normalizacja_e'),'Gain','1/eScale','Position',[245 115 310 145]);
add_block('simulink/Continuous/Transfer Fcn',s('Pochodna filtrowana'),'Numerator','[1 0]','Denominator','[Tf 1]','Position',[225 205 310 245]);
add_block('simulink/Math Operations/Gain',s('Normalizacja_de'),'Gain','1/deScale','Position',[335 210 400 240]);
add_block('simulink/Discontinuities/Saturation',s('Zakres_e'),'UpperLimit','1','LowerLimit','-1','Position',[430 115 475 145]);
add_block('simulink/Discontinuities/Saturation',s('Zakres_de'),'UpperLimit','1','LowerLimit','-1','Position',[430 210 475 240]);
add_block('simulink/Signal Routing/Mux',s('Regresory'),'Inputs','2','Position',[515 110 520 240]);
add_block([source '/Fuzzy Logic ' char(10) 'Controller'],s('Regulator rozmyty'),'Position',[550 145 640 205]);
set_param(s('Regulator rozmyty'),'FIS','''Regulator_LAB5.fis''');
add_block('simulink/Math Operations/Gain',s('Szybkosc zmian Ut'),'Gain','rate','Position',[665 160 715 190]);
add_block('simulink/Continuous/Integrator',s('Napiecie Ut'),'InitialCondition','Ut0','LimitOutput','on','UpperSaturationLimit','Umax','LowerSaturationLimit','Umin','Position',[755 160 805 190]);
connections = {'omega_ref/1','Uchyb/1';'Silnik/3','Uchyb/2';'Uchyb/1','Normalizacja_e/1';'Uchyb/1','Pochodna filtrowana/1';'Pochodna filtrowana/1','Normalizacja_de/1';'Normalizacja_e/1','Zakres_e/1';'Normalizacja_de/1','Zakres_de/1';'Zakres_e/1','Regresory/1';'Zakres_de/1','Regresory/2';'Regresory/1','Regulator rozmyty/1';'Regulator rozmyty/1','Szybkosc zmian Ut/1';'Szybkosc zmian Ut/1','Napiecie Ut/1';'Napiecie Ut/1','Silnik/2';'Uw/1','Silnik/1';'M0/1','Silnik/3'};
for k=1:size(connections,1)
    add_line(model,connections{k,1},connections{k,2},'autorouting','on');
end
scope(model,'Predkosc',{'omega_ref/1','Silnik/3'},[1090 240 1140 285]);
scope(model,'Prady',{'Silnik/1','Silnik/2'},[1090 125 1140 175]);
scope(model,'Sterowanie',{'Napiecie Ut/1','M0/1'},[1090 340 1140 390]);
scope(model,'Blad',{'Uchyb/1'},[165 340 215 375]);
set_param(model,'SolverType','Fixed-step','Solver','ode4','FixedStep','h','StopTime','stop');
save_system(model,[model '.slx']);
close_system(source,0);
open_system(model);

function scope(model,name,signals,pos)
    add_block('simulink/Sinks/Scope',[model '/' name],'NumInputPorts',num2str(numel(signals)),'Position',pos);
    for i=1:numel(signals)
        add_line(model,signals{i},[name '/' num2str(i)],'autorouting','on');
    end
end
