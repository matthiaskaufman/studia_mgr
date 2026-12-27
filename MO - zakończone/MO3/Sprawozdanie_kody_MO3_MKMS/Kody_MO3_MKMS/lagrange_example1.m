function [z,starty] = lagrange_example1()
% Weryfikacja trzech rozwiązań układu Lagrange'a przez fsolve.
starty = [-2.5 4.2 -2; -0.6 2.7 -450; 1.2 0.9 0];
opcje = optimset('Display','off');
z = zeros(3,3);
for k = 1:3
    [p,reszta,flag] = fsolve(@lagrange,starty(k,:),opcje);
    if flag <= 0 || norm(reszta) > 1e-5
        error('fsolve: brak rozwiązania dla startu %d.',k);
    end
    z(k,:) = p;
end
z = sortrows(z,1);
end
