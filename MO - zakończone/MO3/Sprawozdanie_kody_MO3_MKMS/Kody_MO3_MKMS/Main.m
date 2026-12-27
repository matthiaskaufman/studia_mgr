%% MO3 – funkcja Rosenbrocka, wariant b
% Uruchom cały Main.m w MATLAB-ie z Optimization Toolbox.
% Tabele 1–7 pojawią się w konsoli, a wykresy w oknach Figure 1–12.
% Oryginalny przykład dla wariantu a jest w folderze materialy_prowadzacej.
clearvars; close all; clc
format long g

x0 = [-1; 2];
xk = [0.6; 0.4];
starty = [x0, xk];
g = @(x1,x2) x1+x2-2;
h = @(x1,x2) x1+x2-3;
r = [1 10 100 1000];
wagiA = [10 100; 100 100; 1000 100];
wagiB = [1000 100; 1000 10000];

%% Tabele 1 i 2 – ustawienia oraz rozwiązanie analityczne
% Na g=0: x2=2-x1, h=-1, mu=0. Równanie dla t=x1:
% 2*(t-1)*(200*t^2+500*t+201)=0. Rozwiązania w kolejności rosnącego x1:
t = [-5/4-sqrt(223)/20; -5/4+sqrt(223)/20; 1];
punkty = [t, 2-t];
xLok = punkty(1,:);
xGlob = punkty(3,:);

[z,startyL] = lagrange_example1();
assert(max(abs(z(:,1)-t)) < 1e-5,'Punkty fsolve różnią się od analitycznych.');
Element = {'fsolve [x1 x2 lambda]'; 'fmincon'; 'fminunc'; 'Sekwencja r'; ...
           'Próba A [rho_g rho_h]'; 'Próba B [rho_g rho_h]'};
Ustawienia = {mat2str(startyL); 'sqp, Display off, tolerancje domyślne'; ...
    'quasi-newton, Display off, tolerancje domyślne'; mat2str(r); ...
    mat2str(wagiA); mat2str(wagiB)};
Tabela1 = table(Element,Ustawienia)
fprintf('x0: g = %g, h = %g\n',g(x0(1),x0(2)),h(x0(1),x0(2)));
fprintf('xk: g = %g, h = %g\n',g(xk(1),xk(2)),h(xk(1),xk(2)));

x1 = z(:,1); x2 = z(:,2);
f = lagrange_fun(x1,x2);
d2 = 1200*x1.^2 + 1200*x1 - 598;
rodzaj = repmat({'minimum lokalne'},3,1);
rodzaj(d2 < 0) = {'maksimum lokalne'};
[~,iGlob] = min(f);
rodzaj{iGlob} = 'minimum globalne';
Tabela2 = table(x1,x2,z(:,3),zeros(3,1),f,g(x1,x2),h(x1,x2),d2, ...
    'RowNames',rodzaj,'VariableNames',{'x1','x2','lambda','mu','f','g','h','d2'})

%% Tabela 3 – fmincon z obu startów
dane = zeros(2,8);
for s = 1:2
    [x,f,flag,info] = lagrange_example2(starty(:,s));
    gx = g(x(1),x(2)); hx = h(x(1),x(2));
    dane(s,:) = [x(:).', f, abs(gx), hx, max(0,hx), info.iterations, flag];
end
Tabela3 = array2table(dane,'RowNames',{'x0';'xk'},'VariableNames', ...
    {'x1','x2','f','abs_g','h','nar_h','iteracje','exitflag'})

%% Tabela 4 – wspólna waga r, start od wyniku poprzedniej minimalizacji
[dane,sciezkiSekw] = penalty_ex3_iter(x0,r);
Tabela4 = array2table(dane,'VariableNames', ...
    {'r','x1','x2','f','F','abs_g','nar_h','iteracje','exitflag'})

%% Tabele 5 i 6 – niezależne próby A i B
wagi = [wagiA; wagiB];
% Wiersze 1–3 to A1–A3, 4–5 to B1–B2. A3 i B1 mają te same ustawienia.
kolumny = {'rho_g','rho_h','x1','x2','f','Phi','abs_g','h','nar_h', ...
           'iteracje','exitflag','max_h_iter','odl_global'};
wynikiAB = cell(1,2);
sciezkiAB = cell(size(wagi,1),2);
for s = 1:2
    dane = zeros(size(wagi,1),numel(kolumny));
    for k = 1:size(wagi,1)
        [x,Phi,flag,info,sc] = penalty_ex1(starty(:,s),wagi(k,1),wagi(k,2));
        sciezkiAB{k,s} = sc;
        gx = g(x(1),x(2)); hx = h(x(1),x(2));
        maxH = max(h(sc(:,1),sc(:,2)));  % obejmuje start i punkt końcowy
        dane(k,:) = [wagi(k,:), x(:).', lagrange_fun(x), Phi, abs(gx), hx, ...
            max(0,hx), info.iterations, flag, maxH, norm(x(:).'-xGlob)];
    end
    wynikiAB{s} = array2table(dane,'VariableNames',kolumny);
end
Tabela5 = [wynikiAB{1}(1:3,:); wynikiAB{2}(1:3,:)];
Tabela5.Properties.RowNames = {'x0_A1';'x0_A2';'x0_A3';'xk_A1';'xk_A2';'xk_A3'};
disp('Tabela 5 – próba A'); disp(Tabela5)
Tabela6 = [wynikiAB{1}(4:5,:); wynikiAB{2}(4:5,:)];
Tabela6.Properties.RowNames = {'x0_B1';'x0_B2';'xk_B1';'xk_B2'};
disp('Tabela 6 – próba B'); disp(Tabela6)

%% Tabela 7 – porównanie metod dla oryginalnej funkcji f
pola = {'x1','x2','f','abs_g','nar_h'};
minima = [xGlob; xLok];
a = minima(:,1); b = minima(:,2);
% Oba minima analityczne leżą na x2=2-x1: g=0 i h=-1 dokładnie.
analityczne = [minima, lagrange_fun(a,b), zeros(2,2)];
dane = [analityczne; Tabela3{:,pola}; Tabela4{end,pola}; Tabela5{[3 6],pola}];
Tabela7 = array2table(dane,'VariableNames',pola,'RowNames', ...
    {'Lagrange globalne';'Lagrange lokalne';'fmincon x0';'fmincon xk'; ...
     'Kara sekw. r=1000';'A3 x0';'A3 xk'})

wykresy
