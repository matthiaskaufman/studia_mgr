clear; clc; close all;

%% SETUP
[Data, Config] = Setup();

%% OBLICZENIA
FIS = readfis('Regulator_LAB5.fis');
Model = build_model(Data, Config);
Results = model_testing(Model, Data, Config);
    
%% WYNIKI
present_results(Data, Config, FIS, Results);
open_system(Model);
% Aby obejrzec i zmienic regulator w GUI:
% fuzzyLogicDesigner(FIS);

%% Funkcje
function [Data, Config] = Setup()
    % Live Editor moze zwrocic sciezke do pliku tymczasowego.
    % Zmieniamy katalog tylko wtedy, gdy zawiera oba wymagane pliki.
    hasFiles = @(p) ~isempty(p) && ...
        isfile(fullfile(p,'ModelSilnika_MiI.slx')) && ...
        isfile(fullfile(p,'Regulator_LAB5.fis'));
    folder = fileparts(mfilename('fullpath'));
    if ~hasFiles(folder), folder = pwd; end
    if ~hasFiles(folder)
        folder = fileparts(which('MiI_LAB5_FUZZY.m'));
    end
    if ~hasFiles(folder)
        folder = uigetdir(pwd,'Wybierz rozpakowany folder LAB 5');
        assert(ischar(folder),'Anulowano wybor folderu LAB 5.');
    end
    assert(hasFiles(folder), ...
        'Wybrany folder nie zawiera ModelSilnika_MiI.slx i Regulator_LAB5.fis.');
    cd(folder);

    % Warunki pracy (zgodne z instrukcja)
    Config.Uw = 300;             % V
    Config.M0 = 6;               % N*m
    Config.Umin = 0;             % V (praca z dodatnim napieciem)
    Config.Umax = 400;           % V
    Config.rate = 300;           % V/s
    Config.Ts = 0.01;            % s - okres regulatora
    Config.h = 0.001;            % s - krok solvera
    Config.stop = 24;            % s
    Config.eScale = 6;           % rad/s
    Config.deScale = 35;         % rad/s^2

    % Parametry odczytane z oryginalnego modelu silnika.
    Config.Rw = 300;
    Config.Rt = 5;
    Config.G = 4.2;
    Config.Lw = 125;
    Config.Lt = 0.046;
    Config.J = 1;

    % Trajektoria: rampy, skoki i odcinki stale jak na rys. 1.
    t = (0:Config.Ts:Config.stop)';
    r = 30 + 5*t;
    r(t >= 3 & t < 6) = 25;
    r(t >= 6 & t < 8) = 60;
    idx = t >= 8 & t < 12; r(idx) = 60-5*(t(idx)-8);
    r(t >= 12 & t < 15) = 40;
    idx = t >= 15 & t < 18; r(idx) = 40-(28/3)*(t(idx)-15);
    r(t >= 18 & t < 19) = 12;
    idx = t >= 19; r(idx) = 12+(33/5)*(t(idx)-19);

    % Zaklocenie: +/-50% momentu nominalnego.
    M = Config.M0*ones(size(t));
    M(t >= 4 & t < 9) = 1.5*Config.M0;
    M(t >= 9 & t < 14) = 0.5*Config.M0;
    M(t >= 14 & t < 19) = 1.5*Config.M0;

    Data.t = t;
    Data.reference = r;
    Data.load = M;

    % Start w ustalonym punkcie pracy (omega0 z rys. 1).
    % Zmiana tylko warunkow poczatkowych kopii modelu, nie rownan.
    Config.omega0 = r(1);
    Config.Iw0 = Config.Uw/Config.Rw;
    Config.It0 = Config.M0/(Config.G*Config.Iw0);
    Config.Ut0 = Config.Rt*Config.It0+Config.G*Config.Iw0*Config.omega0;
end

function model = build_model(Data, C)
    % Tworzymy nowy model, nie nadpisujac modelu prowadzacego.
    source = 'ModelSilnika_MiI';
    model = 'MiI_LAB5_Regulacja';
    if bdIsLoaded(model), close_system(model,0); end
    load_system(source);
    load_system('simulink');
    if isfile([model '.slx'])
        % Ponowne uruchomienie odtwarza wygenerowany model.
        delete([model '.slx']);
    end
    new_system(model,'Model');
    s = @(name) [model '/' name];

    % Kopia oryginalnego obiektu (Uw, Ut, M0 -> Iw, It, omega).
    plant = [source '/OBCOWZBUDNY SILNIK PRADU STALEGO'];
    add_block(plant,s('Silnik'),'Position',[1030 125 1190 285]);
    set_param(s('Silnik/Integrator'),'InitialCondition','Iw0');
    set_param(s('Silnik/Integrator1'),'InitialCondition','It0');
    set_param(s('Silnik/Integrator2'),'InitialCondition','omega0');

    % Zmienne zapisane w model workspace, aby model byl samodzielny.
    mw = get_param(model,'ModelWorkspace');
    names = fieldnames(C);
    for i = 1:numel(names), assignin(mw,names{i},C.(names{i})); end
    assignin(mw,'ref_signal',timeseries(Data.reference,Data.t));
    assignin(mw,'load_signal',timeseries(Data.load,Data.t));

    % Wejscia i uchyb e = omega_ref - omega.
    add_block('simulink/Sources/From Workspace',s('omega_ref'), ...
        'VariableName','ref_signal','Interpolate','off','SampleTime','Ts', ...
        'OutputAfterFinalValue','Holding final value', ...
        'Position',[30 115 145 145]);
    add_block('simulink/Sources/Constant',s('Uw'),'Value','Uw', ...
        'Position',[925 55 980 85]);
    add_block('simulink/Sources/From Workspace',s('M0'), ...
        'VariableName','load_signal','Interpolate','off','SampleTime','Ts', ...
        'OutputAfterFinalValue','Holding final value', ...
        'Position',[865 280 980 310]);
    add_block('simulink/Math Operations/Sum',s('Uchyb'),'Inputs','+-', ...
        'Position',[175 115 205 145]);
    add_block('simulink/Discrete/Zero-Order Hold',s('Probkowanie'), ...
        'SampleTime','Ts','Position',[235 115 285 145]);

    % Drugie wejscie: pochodna uchybu liczona roznica wsteczna.
    add_block('simulink/Discrete/Unit Delay',s('e_poprzedni'), ...
        'SampleTime','Ts','InitialCondition','0','Position',[310 230 360 260]);
    add_block('simulink/Math Operations/Sum',s('Roznica_e'),'Inputs','+-', ...
        'Position',[395 195 425 225]);
    add_block('simulink/Math Operations/Gain',s('Normalizacja_e'), ...
        'Gain','1/eScale','Position',[330 115 395 145]);
    add_block('simulink/Math Operations/Gain',s('Normalizacja_de'), ...
        'Gain','1/(Ts*deScale)','Position',[450 195 530 225]);
    add_block('simulink/Discontinuities/Saturation',s('Zakres_e'), ...
        'UpperLimit','1','LowerLimit','-1','Position',[450 115 500 145]);
    add_block('simulink/Discontinuities/Saturation',s('Zakres_de'), ...
        'UpperLimit','1','LowerLimit','-1','Position',[550 195 600 225]);
    add_block('simulink/Signal Routing/Mux',s('Regresory'), ...
        'Inputs','2','Position',[635 110 640 225]);

    % Blok Fuzzy Logic Controller z dostarczonego modelu.
    fuzzy = [source '/Fuzzy Logic ' char(10) 'Controller'];
    add_block(fuzzy,s('Regulator rozmyty'),'Position',[675 135 775 195]);
    set_param(s('Regulator rozmyty'),'FIS','''Regulator_LAB5.fis''');

    % Wyjscie FIS: znormalizowana szybkosc zmian napiecia [-1,1].
    % Delta Ut = FIS*rate*Ts, a Ut = sat(Ut_poprzednie + Delta Ut).
    add_block('simulink/Math Operations/Gain',s('Delta_Ut'), ...
        'Gain','rate*Ts','Position',[795 145 850 175]);
    add_block('simulink/Math Operations/Sum',s('Akumulator'),'Inputs','++', ...
        'Position',[875 145 905 175]);
    add_block('simulink/Discontinuities/Saturation',s('Limit_Ut'), ...
        'UpperLimit','Umax','LowerLimit','Umin','Position',[930 145 980 175]);
    add_block('simulink/Discrete/Unit Delay',s('Ut_poprzednie'), ...
        'SampleTime','Ts','InitialCondition','Ut0','Position',[925 215 980 245]);

    wire(model,'omega_ref/1','Uchyb/1');
    wire(model,'Silnik/3','Uchyb/2');
    wire(model,'Uchyb/1','Probkowanie/1');
    wire(model,'Probkowanie/1','Normalizacja_e/1');
    wire(model,'Probkowanie/1','e_poprzedni/1');
    wire(model,'Probkowanie/1','Roznica_e/1');
    wire(model,'e_poprzedni/1','Roznica_e/2');
    wire(model,'Roznica_e/1','Normalizacja_de/1');
    wire(model,'Normalizacja_e/1','Zakres_e/1');
    wire(model,'Normalizacja_de/1','Zakres_de/1');
    wire(model,'Zakres_e/1','Regresory/1');
    wire(model,'Zakres_de/1','Regresory/2');
    wire(model,'Regresory/1','Regulator rozmyty/1');
    wire(model,'Regulator rozmyty/1','Delta_Ut/1');
    wire(model,'Delta_Ut/1','Akumulator/1');
    wire(model,'Ut_poprzednie/1','Akumulator/2');
    wire(model,'Akumulator/1','Limit_Ut/1');
    wire(model,'Limit_Ut/1','Ut_poprzednie/1'); % anti-windup: pamietamy ograniczone Ut
    wire(model,'Limit_Ut/1','Silnik/2');
    wire(model,'Uw/1','Silnik/1');
    wire(model,'M0/1','Silnik/3');

    % Rejestracja sygnalow, wykresy tworzone w MATLAB-ie.
    log_signal(model,'omega_ref/1','ref_log',[145 20 245 45]);
    log_signal(model,'M0/1','load_log',[1020 325 1120 350]);
    log_signal(model,'Limit_Ut/1','ut_log',[1020 20 1120 45]);
    log_signal(model,'Silnik/1','iw_log',[1240 115 1340 140]);
    log_signal(model,'Silnik/2','it_log',[1240 180 1340 205]);
    log_signal(model,'Silnik/3','omega_log',[1240 250 1340 275]);
    log_signal(model,'Probkowanie/1','error_log',[255 325 355 350]);
    set_param(model,'SolverType','Fixed-step','Solver','ode4', ...
        'FixedStep',num2str(C.h),'StopTime',num2str(C.stop), ...
        'ReturnWorkspaceOutputs','on');
    save_system(model,[model '.slx']);
    close_system(source,0);
end

function wire(model,src,dst)
    add_line(model,src,dst,'autorouting','on');
end

function log_signal(model,src,name,pos)
    add_block('simulink/Sinks/To Workspace',[model '/' name], ...
        'VariableName',name,'SaveFormat','Timeseries','MaxDataPoints','inf', ...
        'Position',pos);
    wire(model,src,[name '/1']);
end

function R = model_testing(model, Data, C)
    out = sim(model);
    R.t = (0:C.h:C.stop)';
    % Sygnaly dyskretne odtwarzane jako ZOH, stany silnika liniowo.
    R.reference = interp1(round(Data.t,9),Data.reference,round(R.t,9),'previous');
    R.load = interp1(round(Data.t,9),Data.load,round(R.t,9),'previous');
    R.omega = resample_log(out.get('omega_log'),R.t,'linear');
    R.Iw = resample_log(out.get('iw_log'),R.t,'linear');
    R.It = resample_log(out.get('it_log'),R.t,'linear');
    R.Ut = resample_log(out.get('ut_log'),R.t,'previous');
    R.error = R.reference-R.omega;
    R.Ut_sample = resample_log(out.get('ut_log'),Data.t,'previous');
    R.rate = [0;diff(R.Ut_sample)/C.Ts];
    R.RMSE = sqrt(mean(R.error.^2));
    R.MAE = mean(abs(R.error));
    R.max_error = max(abs(R.error));
    R.max_rate = max(abs(R.rate));
    assert(all(isfinite(R.omega)) && all(isfinite(R.Ut)), 'Niepoprawne wyniki symulacji');
    assert(min(R.Ut)>=C.Umin-1e-6 && max(R.Ut)<=C.Umax+1e-6,'Przekroczono limit Ut');
    assert(R.max_rate<=C.rate+1e-5,'Przekroczono limit przyrostu Ut');
end

function y = resample_log(signal,t,method)
    [time,idx] = unique(round(signal.Time(:),9),'last');
    values = squeeze(signal.Data);
    values = values(:);
    % Extrap tylko na wypadek rozbieznosci zaokraglenia ostatniej probki.
    y = interp1(time,values(idx),round(t,9),method,'extrap');
end

function present_results(Data,C,FIS,R)
    fprintf('\nLAB 5 - REGULATOR ROZMYTY PI (SUGENO)\n');
    fprintf('Uw = %.0f V, M0 = %.1f N*m, zakres momentu: %.1f - %.1f N*m\n', ...
        C.Uw,C.M0,min(R.load),max(R.load));
    fprintf('RMSE = %.4f rad/s, MAE = %.4f rad/s, max |e| = %.4f rad/s\n', ...
        R.RMSE,R.MAE,R.max_error);
    fprintf('Ut min/max = %.3f / %.3f V, max |Delta Ut/Ts| = %.3f V/s\n', ...
        min(R.Ut),max(R.Ut),R.max_rate);
    fprintf('It min/max = %.3f / %.3f A\n',min(R.It),max(R.It));
    fprintf('Ograniczenia napiecia i przyrostu: OK\n');

    figure('Name','LAB 5 - sledzenie trajektorii','Color','w');
    tiledlayout(3,1,'TileSpacing','compact');
    nexttile; plot(R.t,R.reference,'k--',R.t,R.omega,'b','LineWidth',1.3);
    ylabel('\omega [rad/s]'); legend('Zadana','Rzeczywista','Location','best');
    title('Sledzenie trajektorii predkosci'); grid on;
    nexttile; plot(R.t,R.error,'b','LineWidth',1.1); yline(0,'k:');
    ylabel('e [rad/s]'); grid on; title('Uchyb regulacji');
    nexttile; stairs(Data.t,Data.load,'r','LineWidth',1.2); hold on;
    yline(C.M0,'k:'); ylim([0 1.7*C.M0]); ylabel('M_0 [N m]'); xlabel('t [s]');
    title('Zmienny moment oporowy'); grid on;
    white_axes();

    figure('Name','LAB 5 - sygnaly sterujace','Color','w');
    tiledlayout(3,1,'TileSpacing','compact');
    nexttile; stairs(Data.t,R.Ut_sample,'b','LineWidth',1.2); hold on;
    yline(C.Umax,'r--'); yline(C.Umin,'r--'); ylim([C.Umin-15 C.Umax+15]);
    ylabel('U_t [V]'); title('Napiecie twornika i ograniczenia'); grid on;
    nexttile; stairs(Data.t,R.rate,'b','LineWidth',1); hold on;
    yline(C.rate,'r--'); yline(-C.rate,'r--'); ylim(1.15*C.rate*[-1 1]);
    ylabel('\Delta U_t/T_s [V/s]'); title('Szybkosc zmian sygnalu sterujacego'); grid on;
    nexttile; plot(R.t,R.Iw,'k',R.t,R.It,'b','LineWidth',1.1);
    ylabel('I [A]'); xlabel('t [s]'); legend('I_w','I_t','Location','best');
    title('Prady silnika'); grid on;
    white_axes();

    figure('Name','LAB 5 - funkcje przynaleznosci','Color','w');
    tiledlayout(2,1,'TileSpacing','compact');
    for i=1:2
        nexttile; [x,mf] = plotmf(FIS,'input',i); plot(x,mf,'LineWidth',1.4);
        legend('NB','NS','ZE','PS','PB','Location','best'); grid on;
        if i==1, xlabel('e / eScale'); else, xlabel('(de/dt) / deScale'); end
        ylabel('Stopien przynaleznosci'); ylim([0 1.1]);
    end
    white_axes();

    figure('Name','LAB 5 - powierzchnia regulatora','Color','w');
    [E,DE] = meshgrid(linspace(-1,1,51));
    Z = reshape(evalfis(FIS,[E(:),DE(:)]),size(E));
    surf(E,DE,C.rate*Z,'EdgeColor','none'); colorbar; grid on;
    xlabel('e / eScale'); ylabel('(de/dt) / deScale'); zlabel('dU_t/dt [V/s]');
    title('Powierzchnia sterowania Sugeno'); view(135,30); white_axes();
end

function white_axes()
    ax = findall(gcf,'Type','axes');
    set(ax,'Color','w','XColor','k','YColor','k','ZColor','k');
    for i=1:numel(ax)
        ax(i).Title.Color='k';
    end
    lg = findall(gcf,'Type','legend');
    set(lg,'Color','w','TextColor','k','EdgeColor',[.6 .6 .6]);
end
