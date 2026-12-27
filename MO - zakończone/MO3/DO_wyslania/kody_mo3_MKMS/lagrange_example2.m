function [x,f,flag,wynik] = lagrange_example2(x0)
% fmincon dla wariantu b, według schematu z lab6_punkt_a.m.
A = [1 1];   b = 3;
Aeq = [1 1]; beq = 2;
opcje = optimoptions('fmincon','Algorithm','sqp','Display','off');
[x,f,flag,wynik] = fmincon(@lagrange_fun,x0,A,b,Aeq,beq,[],[],[],opcje);
end
