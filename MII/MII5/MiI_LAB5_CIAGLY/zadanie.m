%% Parametry symulacji i regulatora
h = 0.001;
stop = 24;
Uw = 300; % napięcie wzbudzenia
M0 = 6;
Umin = 0;
Umax = 400;
rate = 300;
eScale = 6;
deScale = 35;
Tf = 0.02; % stala czasowa filtru pochodnej [s]

%% Parametry silnika (zgodne z oryginalnym modelem)
Rw = 300;
Rt = 5;
G = 4.2;
Lw = 125;
Lt = 0.046;
J = 1;

%% Trajektoria zadana predkosci
t = [0;3;3;6;6;8;12;15;18;19;24];
r = [30;45;25;25;60;60;40;40;12;12;45];
ref_signal = [t r];

%% Moment obciazenia
load_signal = [0 M0;4 M0;4 1.5*M0;9 1.5*M0;9 0.5*M0;14 0.5*M0;14 1.5*M0;19 1.5*M0;19 M0;24 M0];

%% Warunki poczatkowe
omega0 = r(1);
Iw0 = Uw/Rw;
It0 = M0/(G*Iw0);
Ut0 = Rt*It0 + G*Iw0*omega0;
FIS = readfis('Regulator_LAB5.fis');
