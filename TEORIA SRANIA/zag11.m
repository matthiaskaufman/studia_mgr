clear all; close all; clc;

A = [0 1; -2 -3];
B = [0; 1];
C = [1 -1];
D = 0;

sys = ss(A, B, C, D);

t = 0:0.01:8;
u = ones(size(t));
x0 = [0; 0];

% odpowiedz calkowita
[y, t, x] = lsim(sys, u, t, x0);

% skladowa swobodna i wymuszona
[y_sw, t, x_sw] = initial(sys, x0, t);
x_wym = x - x_sw;

% sprawdzenie wzorow z kartki (podpunkt b i c)
x1_wz = 0.5 - exp(-t) + 0.5*exp(-2*t);
x2_wz = exp(-t) - exp(-2*t);
y_wz = 0.5 - 2*exp(-t) + 1.5*exp(-2*t);

% wykresy
figure(1)
subplot(3,1,1)
plot(t, x(:,1), t, x_sw(:,1), '--', t, x_wym(:,1), ':')
grid on
title('Stan x1')
legend('x1', 'x1 swobodna', 'x1 wymuszona')

subplot(3,1,2)
plot(t, x(:,2), t, x_sw(:,2), '--', t, x_wym(:,2), ':')
grid on
title('Stan x2')
legend('x2', 'x2 swobodna', 'x2 wymuszona')

subplot(3,1,3)
plot(t, y, t, y_wz, '--')
grid on
title('Wyjscie y')
legend('y symulacja', 'y ze wzoru')