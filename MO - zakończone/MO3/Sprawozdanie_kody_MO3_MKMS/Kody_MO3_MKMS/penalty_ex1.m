function [x,Phi,flag,wynik,sciezka] = penalty_ex1(x0,rg,rh)
% Jeden przebieg kary, z zapisem iteracji jak w lab6_punkt_a.m.
if nargin < 3
    rh = rg;
end
g = @(x) x(1)+x(2)-2;
h = @(x) x(1)+x(2)-3;
kara = @(x) lagrange_fun(x) + rg*g(x)^2 + rh*max(0,h(x))^2;
sciezka = x0(:).';
opcje = optimoptions('fminunc','Algorithm','quasi-newton','Display','off', ...
    'OutputFcn',@zapisz);
[x,Phi,flag,wynik] = fminunc(kara,x0,opcje);
if ~isequal(sciezka(end,:),x(:).')
    sciezka(end+1,:) = x(:).';
end

    function stop = zapisz(p,~,stan)
        stop = false;
        if strcmp(stan,'iter') && ~isequal(p(:).',sciezka(end,:))
            sciezka(end+1,:) = p(:).';
        end
    end
end
