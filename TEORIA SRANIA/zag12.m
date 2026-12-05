clear; close all; clc;

% dane z pliku P00 dla ZPK1
m = 0.9048;
r = 0.03;
J = 0.0676;
Jk = 0.000326;
g = 9.81;
p0 = 0.251;
k = m / (Jk/(r^2) + m);
M = m*p0^2 + J + Jk;

% macierze zlinearyzowane
A = [0 1 0 0;
     0 0 -k*g 0;
     0 0 0 1;
     -m*g/M 0 0 0];
B = [0; 0; 0; 1/M];
C = [1 0 0 0];
D = 0;

sys = ss(A, B, C, D);

% podpunkt a, b, c - stabilnosc wewnetrzna
wart_wlasne = eig(A)

% podpunkt d - rownanie Lapunowa
Q = eye(4);
try
    P = lyap(A', Q)
    eig_P = eig(P)
catch
    disp('Brak rozwiazania rownania Lapunowa (uklad niestabilny, bieguny +w i -w)')
end

% podpunkt e - wybrany warunek poczatkowy, u = 0
t = 0:0.01:2;
u0 = zeros(size(t));
x0 = [0.01; 0; 0; 0];

[y_e, t, x_e] = lsim(sys, u0, t, x0);

figure(1)
subplot(2,2,1)
plot(t, x_e(:,1), 'LineWidth', 1.5); grid on;
title('x1 (polozenie kulki)'); xlabel('t [s]'); ylabel('x1');

subplot(2,2,2)
plot(t, x_e(:,2), 'LineWidth', 1.5); grid on;
title('x2 (predkosc kulki)'); xlabel('t [s]'); ylabel('x2');

subplot(2,2,3)
plot(t, x_e(:,3), 'LineWidth', 1.5); grid on;
title('x3 (kat belki)'); xlabel('t [s]'); ylabel('x3');

subplot(2,2,4)
plot(t, x_e(:,4), 'LineWidth', 1.5); grid on;
title('x4 (predkosc katowa)'); xlabel('t [s]'); ylabel('x4');

figure(2)
subplot(1,2,1)
plot(x_e(:,1), x_e(:,2), 'LineWidth', 1.5); grid on;
title('Zaleznosc x2 od x1'); xlabel('x1'); ylabel('x2');

subplot(1,2,2)
plot(x_e(:,3), x_e(:,4), 'LineWidth', 1.5); grid on;
title('Zaleznosc x4 od x3'); xlabel('x3'); ylabel('x4');

% podpunkt f, g - stabilnosc zewnetrzna (BIBO)
H = tf(sys)
bieguny = pole(H)

% podpunkt h - warunek poczatkowy + skok jednostkowy
u_skok = ones(size(t));
[y_h, t, x_h] = lsim(sys, u_skok, t, x0);

figure(3)
subplot(2,1,1)
plot(t, x_h, 'LineWidth', 1.5); grid on;
title('Zmienne stanu (x0 + skok)'); xlabel('t [s]'); ylabel('x(t)');
legend('x1', 'x2', 'x3', 'x4');

subplot(2,1,2)
plot(t, y_h, 'r', 'LineWidth', 1.5); grid on;
title('Wyjscie y(t) (x0 + skok)'); xlabel('t [s]'); ylabel('y(t)');