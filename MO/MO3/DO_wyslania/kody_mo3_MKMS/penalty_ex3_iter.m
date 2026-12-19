function [wyniki,sciezki] = penalty_ex3_iter(x0,r)
% Tylko w tej serii poprzedni wynik jest startem kolejnego przebiegu.
wyniki = zeros(numel(r),9);
sciezki = cell(numel(r),1);
for k = 1:numel(r)
    [x,F,flag,info,sciezki{k}] = penalty_ex1(x0,r(k));
    g = x(1)+x(2)-2;
    h = x(1)+x(2)-3;
    wyniki(k,:) = [r(k), x(:).', lagrange_fun(x), F, abs(g), max(0,h), ...
                   info.iterations, flag];
    x0 = x;
end
end
