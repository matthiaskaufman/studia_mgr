clear all; close all; clc;

A = [0 1; -2 -3];
B = [0; 1];
C = [1 -1];
D = 0;

x0 = [0; 0];

% podpunkt a - macierz tranzycji w s i w t (np. dla t=1s)
sys_phi = ss(A, eye(2), eye(2), zeros(2));
Phi_s = tf(sys_phi)
Phi_t_1 = expm(A * 1)

% symulacja (podpunkt b, c, d)
sys = ss(A, B, C, D);

t = 0:0.01:8;
u = ones(size(t));

% odpowiedz calkowita
[y, t, x] = lsim(sys, u, t, x0);

% skladowa swobodna i wymuszona
[y_sw, t, x_sw] = initial(sys, x0, t);
x_wym = x - x_sw;

% sprawdzenie wzorow z kartki
x1_wz = 0.5 - exp(-t) + 0.5*exp(-2*t);
x2_wz = exp(-t) - exp(-2*t);
y_wz = 0.5 - 2*exp(-t) + 1.5*exp(-2*t);

% wykresy
figure(1)
subplot(3,1,1)
plot(t, x(:,1), 'b', t, x_sw(:,1), 'g--', t, x_wym(:,1), 'r:', t, x1_wz, 'k-.', 'LineWidth', 1.5)
grid on
title('Stan x1')
xlabel('t [s]')
ylabel('x1(t)')
legend('x1', 'x1 swobodna', 'x1 wymuszona', 'x1 wzor')

subplot(3,1,2)
plot(t, x(:,2), 'b', t, x_sw(:,2), 'g--', t, x_wym(:,2), 'r:', t, x2_wz, 'k-.', 'LineWidth', 1.5)
grid on
title('Stan x2')
xlabel('t [s]')
ylabel('x2(t)')
legend('x2', 'x2 swobodna', 'x2 wymuszona', 'x2 wzor')

subplot(3,1,3)
plot(t, y, 'b', t, y_wz, 'r--', 'LineWidth', 1.5)
grid on
title('Wyjscie y')
xlabel('t [s]')
ylabel('y(t)')
legend('y symulacja', 'y ze wzoru')