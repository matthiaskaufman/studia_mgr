%% 1. Zadanie i rozwiazanie analityczne
% Uruchamiaj sekcje od gory przyciskiem Run Section.
% MATLAB z Optimization Toolbox. Wyniki pojawiaja sie w Command Window.

f = @(x) 100*(x(2)-x(1)^2)^2 + (1-x(1))^2;
g = @(x) x(1)+x(2)-1;
h = @(x) x(1)+x(2)-2;

x0 = [-1; 2];
xKontrola = [0.6; 0.4];
[g(x0), h(x0)]                        % Oczekiwane: [0, -1]

t = sort(roots([200 300 -99 -101]));
q = 100*(1-t-t.^2).^2 + (1-t).^2;

q2 = 1200*t.^2 + 1200*t - 198;

disp('Kandydaci: x1,    x2,      f,      q" ')
kandydaci = [t, 1-t, q, q2]           % Kolumny: x1, x2, f, q''
[fGlobal, i] = min(q);
xGlobal = [t(i); 1-t(i)]
fGlobal

%% 2. fmincon: minimalizacja f z ograniczeniami
A = [1 1]; b = 2;                    % A*x <= b
Aeq = [1 1]; beq = 1;                % Aeq*x = beq
opcje = optimoptions('fmincon','Algorithm','sqp','Display','off');

[xC, fC, statusC] = fmincon(f,x0,A,b,Aeq,beq,[],[],[],opcje);
[xK, fK, statusK] = fmincon(f,xKontrola,A,b,Aeq,beq,[],[],[],opcje);

% Kolumny: x1, x2, f(x), |g(x)|, max(0,h(x)), status
disp('Kolumny:  x1,     x2,      f(x),    |g(x)|,    max(0,h(x)),   status')
start_x0 = [xC', fC, abs(g(xC)), max(0,h(xC)), statusC]
start_xKontrola = [xK', fK, abs(g(xK)), max(0,h(xK)), statusK]


%% 3. fminunc: minimalizacja funkcji kary bez ograniczen
% Najpierw uruchom dla ustawien nizej. Potem zmieniaj jedna wage naraz.
rg = 10;
rh = 100;
Phi = @(x) f(x) + rg*g(x)^2 + rh*max(0,h(x))^2;  % funkcja z karą
opcjeKary = optimoptions('fminunc','Algorithm','quasi-newton','Display','iter');

[xP, phiP, statusP] = fminunc(Phi,x0,opcjeKary);
[xPK, phiPK, statusPK] = fminunc(Phi,xKontrola,opcjeKary);

% Kolumny: x1, x2, f(x), Phi(x), |g(x)|, h(x), max(0,h(x)), status
disp('Kolumny:    x1,    x2,    f(x),   Phi(x),   |g(x)|,   h(x),   max(0,h(x)),  status')
kara_start_x0 = [xP', f(xP), phiP, abs(g(xP)), h(xP), max(0,h(xP)), statusP]
kara_start_xKontrola = [xPK', f(xPK), phiPK, abs(g(xPK)), h(xPK), max(0,h(xPK)), statusPK]

%% 4. Warstwice i powierzchnia funkcji kary
xx = linspace(0.1,1.25,180);
yy = linspace(-0.12,1.5,180);
[X,Y] = meshgrid(xx,yy);
F = 100*(Y-X.^2).^2 + (1-X).^2;

figure
[~, warstwice] = contour(X,Y,F,[0.15 0.2 0.5 1 2 5 10 20 50 100]);
hold on
rownosc = plot(xx,1-xx,'b-','LineWidth',2);
granica = plot(xx,2-xx,'r--','LineWidth',2);
minimum = plot(xGlobal(1),xGlobal(2),'ko','MarkerFaceColor','y');
xlim([min(xx),max(xx)]); ylim([min(yy),max(yy)]);
xlabel('x_1'); ylabel('x_2');
legend([warstwice,rownosc,granica,minimum], ...
    {'f(x)','g = 0','h = 0','minimum warunkowe globalne'},'Location','northwest');
title('Warstwice Rosenbrocka i ograniczenia');

% Stale wagi wykresu, niezalezne od ostatniej proby z sekcji 3.
G = X+Y-1;
H = X+Y-2;
P = F + 10*G.^2 + 100*max(0,H).^2;
figure
surf(X,Y,P,'EdgeColor','none');
view(-42,32)
xlabel('x_1'); ylabel('x_2'); zlabel('Phi(x)');
title('Przykład: funkcja kary dla rho_g = 10 i rho_h = 100');
colorbar

%% 5. Szeroki wykres Rosenbrocka i oba minima warunkowe
xSzeroko = linspace(-2.2, 1.5, 250);
ySzeroko = linspace(-0.5, 3.3, 250);
[XS, YS] = meshgrid(xSzeroko, ySzeroko);

FS = 100*(YS - XS.^2).^2 + (1 - XS).^2;

% W macierzy kandydaci kolumna 4 zawiera q''.
% Dodatnie q'' oznacza minimum lokalne na prostej g = 0.
minima = kandydaci(kandydaci(:,4) > 0, 1:2);

figure
[~, w] = contour(XS, YS, FS, [0.15 0.5 1 2 5 10 25 50 100 200 500]);
hold on
r = plot(xSzeroko, 1-xSzeroko, 'b-', 'LineWidth', 1.5);
n = plot(xSzeroko, 2-xSzeroko, 'r--', 'LineWidth', 1.5);
m = plot(minima(:,1), minima(:,2), 'ko', ...
    'MarkerFaceColor', 'y', 'MarkerSize', 8);
b0 = plot(1, 1, 'kp', 'MarkerFaceColor', 'w', 'MarkerSize', 11);

xlim([-2.2 1.5]); ylim([-0.5 3.3]);
xlabel('x_1'); ylabel('x_2');
title('Rosenbrock i oba minima warunkowe');
legend([w r n m b0], {'Warstwice f', 'g = 0', 'h = 0', ...
    'Minima na g = 0', 'Minimum bez ograniczen'}, 'Location', 'best');
grid on


%% 6. Trajektorie fminunc dla prob A i B
start = x0;                       % Potem mozna wpisac: start = xKontrola;

% Kazdy wiersz to para [rho_g, rho_h].
wagiA = [10,   100;
         100,  100;
         1000, 100];

wagiB = [1000, 100;
         1000, 10000];

proby = {wagiA, wagiB};
tytuly = {'A: zmieniamy wage rownosci', ...
          'B: zmieniamy wage nierownosci'};
wynikiProb = cell(1, 2);

figure
for seria = 1:2
    subplot(1, 2, seria)

    % Szare warstwice oryginalnej funkcji Rosenbrocka z sekcji 5.
    poziomy = [0.15 0.5 1 2 5 10 25 50 100 200 500];
    contour(XS, YS, FS, poziomy, ...
        'LineColor', [0.72 0.72 0.72], ...
        'HandleVisibility', 'off');
    
    hold on
    grid on
    
    % Granice ograniczen. Nie dodajemy ich do legendy trajektorii.
    plot(xSzeroko, 1-xSzeroko, 'k--', 'HandleVisibility', 'off'); % g = 0
    plot(xSzeroko, 2-xSzeroko, 'k:',  'HandleVisibility', 'off'); % h = 0
    
    wagi = proby{seria};
    dane = zeros(size(wagi,1), 10);
    kolory = lines(size(wagi,1));

    for k = 1:size(wagi,1)
        rg = wagi(k,1);
        rh = wagi(k,2);
        PhiProba = @(x) f(x) + rg*g(x)^2 + rh*max(0,h(x))^2;

        [xKoniec, phiK, status, sciezka] = sledzFminunc(PhiProba, start);

        % Kropki to kolejne iteracje; kwadrat to punkt koncowy.
        plot(sciezka(:,1), sciezka(:,2), '.-', ...
            'Color', kolory(k,:), 'LineWidth', 1.4, ...
            'DisplayName', sprintf('rg = %g, rh = %g', rg, rh));
        plot(xKoniec(1), xKoniec(2), 's', 'Color', kolory(k,:), ...
            'MarkerFaceColor', kolory(k,:), 'HandleVisibility', 'off');

        dane(k,:) = [rg, rh, xKoniec', f(xKoniec), phiK, ...
            abs(g(xKoniec)), h(xKoniec), max(0,h(xKoniec)), status];
    end

    plot(start(1), start(2), 'ko', 'MarkerFaceColor', 'k', ...
        'DisplayName', 'Wspolny start');
    xlabel('x_1'); ylabel('x_2');
    title(tytuly{seria});
    legend('Location', 'best');

    wynikiProb{seria} = array2table(dane, 'VariableNames', ...
        {'rho_g','rho_h','x1','x2','f','Phi','abs_g','h','naruszenie_h','status'});
end

disp('Proba A'); disp(wynikiProb{1})
disp('Proba B'); disp(wynikiProb{2})

function [xKoniec, phiK, status, sciezka] = sledzFminunc(PhiProba, start)
    sciezka = start(:).';          % Pierwszy wiersz to punkt startowy
    opcje = optimoptions('fminunc', 'Algorithm', 'quasi-newton', ...
        'Display', 'off', 'OutputFcn', @zapiszPunkt);

    [xKoniec, phiK, status] = fminunc(PhiProba, start, opcje);

    function stop = zapiszPunkt(x, ~, stan)
        stop = false;              % Zapis nie przerywa obliczen
        if strcmp(stan, 'iter')
            sciezka(end+1,:) = x(:).';
        end
    end
end