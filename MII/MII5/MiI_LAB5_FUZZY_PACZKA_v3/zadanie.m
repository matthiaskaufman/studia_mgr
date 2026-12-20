%% Parametry symulacji
Ts = 0.01;      % Okres probkowania [s]
h = 0.001;      % Krok solvera [s]
stop = 24;      % Czas symulacji [s]

%% Warunki pracy
Uw = 300;       % Napiecie wzbudzenia [V]
M0 = 6;         % Nominalny moment oporowy [Nm]

%% Ograniczenia sterowania
Umin = 0;       % Minimalne napiecie twornika [V]
Umax = 400;     % Maksymalne napiecie twornika [V]
rate = 300;     % Maksymalna szybkosc zmian Ut [V/s]

%% Parametry regulatora
eScale = 6;     % Skalowanie uchybu
deScale = 35;   % Skalowanie pochodnej uchybu

%% Parametry silnika
Rw = 300;
Rt = 5;
G = 4.2;
Lw = 125;
Lt = 0.046;
J = 1;

%% Wektor czasu
t = (0:Ts:stop)';

%% Trajektoria zadana predkosci
r = 30 + 5*t;

r(t >= 3 & t < 6) = 25;
r(t >= 6 & t < 8) = 60;

idx = t >= 8 & t < 12;
r(idx) = 60 - 5*(t(idx)-8);

r(t >= 12 & t < 15) = 40;

idx = t >= 15 & t < 18;
r(idx) = 40 - (28/3)*(t(idx)-15);

r(t >= 18 & t < 19) = 12;

idx = t >= 19;
r(idx) = 12 + (33/5)*(t(idx)-19);

ref_signal = timeseries(r,t);

%% Zmienny moment oporowy
M = M0*ones(size(t));

M(t >= 4 & t < 9) = 1.5*M0;
M(t >= 9 & t < 14) = 0.5*M0;
M(t >= 14 & t < 19) = 1.5*M0;

load_signal = timeseries(M,t);

%% Warunki poczatkowe
omega0 = r(1);
Iw0 = Uw/Rw;
It0 = M0/(G*Iw0);
Ut0 = Rt*It0 + G*Iw0*omega0;

%% Wczytanie regulatora
FIS = readfis('Regulator_LAB5.fis');