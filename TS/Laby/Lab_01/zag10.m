clear; clc; format long g;

k = 0:5;
N = length(k);
u = ones(1, N);

y = zeros(1, N); 
for i = 1:(N-1)
    y(i+1) = 0.95 * y(i) + 0.2 * u(i);
end

sys_d = tf([0.2], [1 -0.95], 1);
y_step = step(sys_d, k)';


disp('      k          u[k]        y[k] (równanie)    y[k] (step)')
disp([k', u', y', y_step'])

figure('Name', 'Zagadnienie 10 - Układ I');

subplot(2, 1, 1);
stem(k, u, 'filled', 'LineWidth', 1.5);
grid on;
title('Sygnał wejściowy u[k] (skok jednostkowy)');
xlabel('Próbka k');
ylabel('u[k]');
ylim([0 1.2]);

subplot(2, 1, 2);
stem(k, y, 'r', 'filled', 'LineWidth', 1.5);
grid on;
title('Odpowiedź skokowa układu dyskretnego y[k]');
xlabel('Próbka k');
ylabel('y[k]');