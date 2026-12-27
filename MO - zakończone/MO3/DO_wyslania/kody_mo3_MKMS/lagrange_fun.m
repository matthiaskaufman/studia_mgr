function f = lagrange_fun(x1,x2)
% Rosenbrock dla punktu x albo dla siatki (X,Y).
if nargin == 1
    x2 = x1(2);
    x1 = x1(1);
end
f = 100*(x2-x1.^2).^2 + (1-x1).^2;
end
