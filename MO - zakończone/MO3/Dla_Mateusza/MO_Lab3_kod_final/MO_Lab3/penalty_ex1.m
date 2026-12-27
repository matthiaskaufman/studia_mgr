% Funkcja kary kwadratowej i fminunc
% Na podstawie penalty_ex1.m prowadzacej

function [x,fval,exitflag,output,sciezka] = penalty_ex1(x0,r,rh)

if nargin < 3
    rh = r;
end
sciezka = x0(:).';

f = @(x) 100*(x(2)-x(1)^2)^2 + (1-x(1))^2;
g = @(x) x(1)+x(2)-2;
h = @(x) x(1)+x(2)-3;

options = optimoptions(@fminunc,'Display','off','Algorithm','quasi-newton','OutputFcn',@zapisz);
[x,fval,exitflag,output] = fminunc(@(x) ...
    f(x) + r*g(x)^2 + rh*max(0,h(x))^2, x0, options);

    function stop = zapisz(xk,~,stan)
        stop = false;
        if strcmp(stan,'iter')
            p = xk(:).';
            if norm(p - sciezka(end,:)) > 0
                sciezka(end+1,:) = p;
            end
        end
    end

end