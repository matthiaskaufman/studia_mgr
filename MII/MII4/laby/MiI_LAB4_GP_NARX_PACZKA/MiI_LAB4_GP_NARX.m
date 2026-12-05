clear; clc; close all;

%% SETUP
[Data, Config] = Setup();

%% OBLICZENIA
Models = model_estimation(Data, Config);
Results = model_testing(Data, Models, Config);

%% WYNIKI
present_results(Data, Config, Models, Results);


%% =========================================================
% Funkcje matematyczne
%% =========================================================

function Models = model_estimation(Data, Config)

    % Pkt 3: macierz regresorow i wektor wyjsc (dane uczace)
    [X, Y] = regression_creator(Data.y_ucz, Data.u_ucz);

    % Pkt 4: model ARX - estymacja MNK
    theta = X \ Y;
    a = theta(1);
    b = theta(2);

    % Residua i estymata odchylenia standardowego szumu
    residuals = Y - X * theta;
    Nr = size(X, 1);
    p = size(X, 2);
    sigma_e = sqrt(sum(residuals.^2) / (Nr-p));

    % Parametry obiektu ciaglego (dyskretyzacja ZOH)
    T = -Data.Tp / log(a);
    K = b / (1-a);

    Models.ARX.theta = theta;
    Models.ARX.a = a;
    Models.ARX.b = b;
    Models.ARX.residuals = residuals;
    Models.ARX.sigma_e = sigma_e;
    Models.ARX.T = T;
    Models.ARX.K = K;

    % Pkt 5: GP-NARX z jadrem RBF i zerowa srednia a priori
    % Hiperparametry sa estymowane z danych, nie sa ustalone na stale.
    gp = fitrgp(X, Y, ...
        'BasisFunction', 'none', ...
        'KernelFunction', 'squaredexponential', ...
        'KernelParameters', Config.kernel_initial, ...
        'Sigma', Config.sigma_n_initial, ...
        'FitMethod', 'exact', ...
        'PredictMethod', 'exact', ...
        'Standardize', false);

    % Dla wbudowanego RBF MATLAB zwraca [ell; sigma_f].
    kernel_params = gp.KernelInformation.KernelParameters;
    Models.GP.model = gp;
    Models.GP.ell = kernel_params(1);
    Models.GP.sigma_f = kernel_params(2);
    Models.GP.sigma_n = gp.Sigma;
end

function [X, Y] = regression_creator(y, u)

    % Kazdy wiersz: [y(k-1), u(k-1)]; wyjscie: y(k)
    X = [y(1:end-1), u(1:end-1)];
    Y = y(2:end);
end

function Results = model_testing(Data, Models, Config)

    % Pkt 6: predykcja jednokrokowa (poprzedni POMIAR)
    [Xtest, Ytest] = regression_creator(Data.y_test, Data.u_test);
    gp = Models.GP.model;
    a = Models.ARX.a;
    b = Models.ARX.b;

    y_arx_one = Xtest * Models.ARX.theta;
    [mu_one, sd_one] = predict(gp, Xtest);

    % Pkt 7: symulacja (poprzednia PREDYKCJA)
    N = length(Data.y_test);
    y_arx_roll = zeros(N, 1);
    mu_roll = zeros(N, 1);
    sd_roll = nan(N, 1);

    % Jedyny znany pomiar wyjscia w symulacji: warunek poczatkowy
    y_arx_roll(1) = Data.y_test(1);
    mu_roll(1) = Data.y_test(1);

    for k = 2:N
        y_arx_roll(k) = a*y_arx_roll(k-1) + b*Data.u_test(k-1);

        x_new = [mu_roll(k-1), Data.u_test(k-1)];
        [mu_roll(k), sd_roll(k)] = predict(gp, x_new);
    end

    % Predykcja jednokrokowa dotyczy probek 2:N.
    % Symulacja ma dodatkowo probke 1 (warunek poczatkowy).
    Results.one.y_ARX = y_arx_one;
    Results.one.mu = mu_one;
    Results.one.sd = sd_one;
    Results.roll.y_ARX = y_arx_roll;
    Results.roll.mu = mu_roll;
    Results.roll.sd = sd_roll;

    % MSE i pokrycie pasma: zawsze bez probki k=1.
    Results.one.MSE_ARX = mean((Ytest-y_arx_one).^2);
    Results.one.MSE_GP = mean((Ytest-mu_one).^2);
    Results.one.coverage = band_coverage(Ytest, mu_one, sd_one, Config);

    Results.roll.MSE_ARX = mean((Ytest-y_arx_roll(2:end)).^2);
    Results.roll.MSE_GP = mean((Ytest-mu_roll(2:end)).^2);
    Results.roll.coverage = band_coverage(Ytest, mu_roll(2:end), ...
        sd_roll(2:end), Config);
end

function coverage = band_coverage(y, mu, sd, Config)

    % Procent pomiarow mieszczacych sie w pasmie mu +/- 2SD
    inside = abs(y-mu) <= Config.band_factor*sd;
    coverage = 100 * mean(inside);
end


%% =========================================================
% Prezentacja wynikow
%% =========================================================

function present_results(Data, Config, Models, Results)

    fprintf('\n===== LAB 4 - DANE =====\n');
    fprintf('Tp = %.4f s\n', Data.Tp);
    fprintf('Liczba probek uczacych:  %d\n', length(Data.y_ucz));
    fprintf('Liczba probek testowych: %d\n', length(Data.y_test));

    fprintf('\n===== MODEL ARX - MNK =====\n');
    fprintf('a       = %.6f\n', Models.ARX.a);
    fprintf('b       = %.6f\n', Models.ARX.b);
    fprintf('T       = %.6f s\n', Models.ARX.T);
    fprintf('K       = %.6f\n', Models.ARX.K);
    fprintf('sigma_e = %.6f\n', Models.ARX.sigma_e);

    fprintf('\n===== MODEL GP-NARX - RBF =====\n');
    fprintf('ell     = %.6f\n', Models.GP.ell);
    fprintf('sigma_f = %.6f\n', Models.GP.sigma_f);
    fprintf('sigma_n = %.6f\n', Models.GP.sigma_n);
    fprintf('Roznica sigma_n - sigma_e = %.6f\n', ...
        Models.GP.sigma_n-Models.ARX.sigma_e);

    fprintf('\n===== POROWNANIE NA DANYCH TESTOWYCH =====\n');
    fprintf('%-25s %12s %12s %14s\n', ...
        'Tryb', 'MSE ARX', 'MSE GP', 'Pokrycie GP');
    fprintf('%-25s %12.6f %12.6f %13.2f%%\n', ...
        'Jednokrokowa', Results.one.MSE_ARX, Results.one.MSE_GP, ...
        Results.one.coverage);
    fprintf('%-25s %12.6f %12.6f %13.2f%%\n', ...
        'Symulacja (rollout)', Results.roll.MSE_ARX, Results.roll.MSE_GP, ...
        Results.roll.coverage);

    % W symulacji SD jest lokalne, bez propagacji niepewnosci.
    fprintf('\nUwaga: pasmo rollout nie uwzglednia propagacji niepewnosci.\n');

    show_data(Data);
    show_residuals(Data, Models);
    show_predictions(Data, Config, Results);
    show_metrics(Results);
    show_regressors(Data, Results);
end

function show_data(Data)

    figure('Name', 'LAB 4 - dane', 'Color', 'w', ...
        'Position', [60 70 1250 650]);
    layout = tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    ax = nexttile(layout);
    stairs(Data.t_ucz, Data.u_ucz, 'Color', [0.12 0.42 0.75], 'LineWidth', 1.2);
    title('Wejscie uczace'); xlabel('t [s]'); ylabel('u'); style_axes(ax);
    ax = nexttile(layout);
    stairs(Data.t_test, Data.u_test, 'Color', [0.12 0.42 0.75], 'LineWidth', 1.2);
    title('Wejscie testowe'); xlabel('t [s]'); ylabel('u'); style_axes(ax);
    ax = nexttile(layout);
    plot(Data.t_ucz, Data.y_ucz, 'k-', 'LineWidth', 1.2);
    title('Wyjscie uczace'); xlabel('t [s]'); ylabel('y'); style_axes(ax);
    ax = nexttile(layout);
    plot(Data.t_test, Data.y_test, 'k-', 'LineWidth', 1.2);
    title('Wyjscie testowe'); xlabel('t [s]'); ylabel('y'); style_axes(ax);
end

function show_residuals(Data, Models)

    figure('Name', 'LAB 4 - residua ARX', 'Color', 'w', ...
        'Position', [80 100 1200 450]);
    ax = gca;
    hold on;
    h_res = plot(Data.t_ucz(2:end), Models.ARX.residuals, ...
        'Color', [0.08 0.32 0.75], 'LineWidth', 1.1);
    h_lim = yline(2*Models.ARX.sigma_e, 'r--', 'LineWidth', 1.2);
    yline(-2*Models.ARX.sigma_e, 'r--', 'LineWidth', 1.2);
    yline(0, 'k:');
    title('Residua ARX - dane uczace');
    xlabel('t [s]'); ylabel('e(k)'); style_axes(ax);
    lgd = legend([h_res h_lim], {'Residua', '+/- 2 sigma_e'}, 'Location', 'best');
    style_legend(lgd);
end

function show_predictions(Data, Config, Results)

    figure('Name', 'LAB 4 - predykcja i symulacja', 'Color', 'w', ...
        'Position', [50 50 1450 800]);
    layout = tiledlayout(2, 1, 'TileSpacing', 'compact', 'Padding', 'compact');

    ax = nexttile(layout);
    % Dla one-step rysujemy tylko k=2:N.
    show_test(ax, Data.t_test(2:end), Data.y_test(2:end), ...
        Results.one, Config, 'Predykcja jednokrokowa');

    ax = nexttile(layout);
    % Pasmo rollout dotyczy k=2:N, bo k=1 to warunek poczatkowy.
    show_test(ax, Data.t_test, Data.y_test, Results.roll, Config, ...
        'Symulacja (rollout) - pasmo lokalne');
end

function show_test(ax, t, y, Result, Config, plot_title)

    hold(ax, 'on');
    valid = isfinite(Result.sd);
    t_band = t(valid);
    lower = Result.mu(valid)-Config.band_factor*Result.sd(valid);
    upper = Result.mu(valid)+Config.band_factor*Result.sd(valid);

    h_band = fill(ax, [t_band; flipud(t_band)], ...
        [lower; flipud(upper)], [0.67 0.81 1], ...
        'EdgeColor', 'none', 'FaceAlpha', 0.55);
    h_y = plot(ax, t, y, 'k-', 'LineWidth', 1.2);
    h_arx = plot(ax, t, Result.y_ARX, '--', ...
        'Color', [0.83 0.25 0.16], 'LineWidth', 1.4);
    h_gp = plot(ax, t, Result.mu, '-', ...
        'Color', [0.06 0.31 0.77], 'LineWidth', 1.7);

    % Pomiary poza pasmem GP (bez warunku poczatkowego).
    outside = valid & abs(y-Result.mu) > Config.band_factor*Result.sd;
    h_out = plot(ax, t(outside), y(outside), 'o', ...
        'MarkerSize', 3.5, 'Color', [0.60 0.12 0.60]);

    title(ax, sprintf('%s | MSE ARX = %.5f, GP = %.5f | pokrycie GP = %.1f%%', ...
        plot_title, Result.MSE_ARX, Result.MSE_GP, Result.coverage));
    xlabel(ax, 't [s]'); ylabel(ax, 'y'); style_axes(ax);
    lgd = legend(ax, [h_y h_arx h_gp h_band h_out], ...
        {'Pomiary', 'ARX - MNK', 'Srednia GP', '+/- 2SD', 'Poza pasmem GP'}, ...
        'Location', 'best', 'Orientation', 'horizontal');
    style_legend(lgd);
end

function show_metrics(Results)

    figure('Name', 'LAB 4 - MSE i pokrycie', 'Color', 'w', ...
        'Position', [100 100 1000 480]);
    layout = tiledlayout(1, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    ax = nexttile(layout);
    B = bar([Results.one.MSE_ARX Results.one.MSE_GP; ...
             Results.roll.MSE_ARX Results.roll.MSE_GP]);
    B(1).FaceColor = [0.83 0.25 0.16];
    B(2).FaceColor = [0.06 0.31 0.77];
    xticks([1 2]); xticklabels({'Jednokrokowa', 'Rollout'});
    ylabel('MSE'); title('Blad na danych testowych'); style_axes(ax);
    lgd = legend({'ARX - MNK', 'GP-NARX'}, 'Location', 'northwest');
    style_legend(lgd);

    ax = nexttile(layout);
    hold on;
    h = bar([Results.one.coverage, Results.roll.coverage], 0.6);
    h.FaceColor = [0.06 0.31 0.77];
    h_ref = yline(100*erf(2/sqrt(2)), 'k--', 'LineWidth', 1.3);
    xticks([1 2]); xticklabels({'Jednokrokowa', 'Rollout'});
    ylim([0 105]); ylabel('Pokrycie [%]'); title('Pokrycie pasma GP');
    style_axes(ax);
    lgd = legend(h_ref, '95.45% - rozklad normalny', 'Location', 'south');
    style_legend(lgd);
end

function show_regressors(Data, Results)

    % Dodatkowy wykres: czy regresory testowe leza w obszarze uczenia?
    [Xtrain, ~] = regression_creator(Data.y_ucz, Data.u_ucz);
    [Xtest, ~] = regression_creator(Data.y_test, Data.u_test);
    Xroll = [Results.roll.mu(1:end-1), Data.u_test(1:end-1)];

    figure('Name', 'LAB 4 - przestrzen regresorow', 'Color', 'w', ...
        'Position', [100 100 1000 500]);
    ax = gca; hold on;
    h1 = scatter(Xtrain(:,1), Xtrain(:,2), 18, [0.15 0.45 0.78], 'filled');
    h2 = scatter(Xtest(:,1), Xtest(:,2), 18, [0.86 0.30 0.18]);
    h3 = scatter(Xroll(:,1), Xroll(:,2), 12, [0.10 0.60 0.33], '+');
    xlabel('y(k-1)'); ylabel('u(k-1)');
    title('Regresory uczace i testowe'); style_axes(ax);
    lgd = legend([h1 h2 h3], {'Uczenie', 'Test - jednokrokowa', ...
        'Test - rollout GP'}, 'Location', 'best'); style_legend(lgd);
end

function style_axes(ax)
    set(ax, 'Color', 'w', 'XColor', 'k', 'YColor', 'k', ...
        'GridColor', [0.6 0.6 0.6], 'FontSize', 11, 'Box', 'on');
    ax.Title.Color = 'k';
    ax.XLabel.Color = 'k';
    ax.YLabel.Color = 'k';
    grid(ax, 'on');
end

function style_legend(lgd)
    set(lgd, 'Color', 'w', 'TextColor', 'k', 'EdgeColor', [0.7 0.7 0.7]);
end


%% =========================================================
% Konfiguracja
%% =========================================================

function [Data, Config] = Setup()

    % Plik danych powinien znajdowac sie w tym samym folderze co skrypt.
    Work_data = load('dane_gp.mat');

    Data.Tp = double(Work_data.Tp);
    Data.u_ucz = Work_data.u_ucz(:);
    Data.y_ucz = Work_data.y_ucz(:);
    Data.u_test = Work_data.u_test(:);
    Data.y_test = Work_data.y_test(:);

    Data.t_ucz = (0:length(Data.y_ucz)-1)' * Data.Tp;
    Data.t_test = (0:length(Data.y_test)-1)' * Data.Tp;

    % Poczatkowe parametry GP (nie wartosci koncowe).
    Config.kernel_initial = [1; 1];  % [ell; sigma_f]
    Config.sigma_n_initial = 0.1;
    Config.band_factor = 2;
end
