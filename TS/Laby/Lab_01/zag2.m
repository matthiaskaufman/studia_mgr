clear; clc; 

% uklad II (dyskretny)
A2 = [-1 0; 2 -4];
B2 = [5; 5];
C2 = [0 6];
D2 = 0;

% uklad V 
A5 = [-0.1 0 0 0; 0 0 0 0; 0 0 0 0; 0 0 1 -0.5]; 
B5 = [1 0; 1 0; 0 1; 0 0]; 
C5 = [3 0 2 0; 0 4 0 5];
D5 = [0 0; 0 0]; 

sys2 = ss(A2, B2, C2, D2, -1);
sys5 = ss(A5, B5, C5, D5);

% transmitancja 
sys_tf2 = tf(sys2);
sys_tf5 = tf(sys5);

% zero biegun wzmocnienie 
sys_zpk2 = zpk(sys2);
sys_zpk5 = zpk(sys5);

% wyciagniecie danych i nowe systemy
[num2, den2] = tfdata(sys_tf2, 'v');
[z2, p2, k2] = zpkdata(sys_zpk2, 'v');
sys_tf2_nowy = tf(num2, den2, -1);
sys_zpk2_nowy = zpk(z2, p2, k2, -1);

[num5, den5] = tfdata(sys_tf5);
[z5, p5, k5] = zpkdata(sys_zpk5);
sys_tf5_nowy = tf(num5, den5);
sys_zpk5_nowy = zpk(z5, p5, k5);

% konwersja z powrotem do ss
sys_k1_ss2 = ss(sys_tf2_nowy);
sys_k1_ss5 = ss(sys_tf5_nowy);

sys_k2_ss2 = ss(sys_zpk2_nowy);
sys_k2_ss5 = ss(sys_zpk5_nowy);

[A2_tf, B2_tf, C2_tf, D2_tf] = ssdata(sys_k1_ss2)
[A2_zpk, B2_zpk, C2_zpk, D2_zpk] = ssdata(sys_k2_ss2)

[A5_tf, B5_tf, C5_tf, D5_tf] = ssdata(sys_k1_ss5)
[A5_zpk, B5_zpk, C5_zpk, D5_zpk] = ssdata(sys_k2_ss5)

% podpunkt c - z punktu a

% elementarnie dla II (rzad 2)
P2_elem = [B2, A2*B2];
Q2_elem = [C2; C2*A2];

% elementarnie dla V (rzad 4)
P5_elem = [B5, A5*B5, (A5^2)*B5, (A5^3)*B5];
Q5_elem = [C5; C5*A5; C5*(A5^2); C5*(A5^3)];

% funkcyjnie dla II i V
P2_fun = ctrb(A2, B2);
Q2_fun = obsv(A2, C2);

P5_fun = ctrb(A5, B5);
Q5_fun = obsv(A5, C5);

% rzedy z punktu a
rzad_elem2 = rank(P2_elem)
rzad_fun2 = rank(P2_fun)
rzad_obs2 = rank(Q2_fun)
rzad_obs2e = rank(Q2_elem)

rzad_elem5 = rank(P5_elem)
rzad_fun5 = rank(P5_fun)
rzad_obs5 = rank(Q5_fun)
rzad_obs5e = rank(Q5_elem)

% podpunkt c - z punktu b dla ukladu II
P2_tf_elem = [B2_tf, A2_tf*B2_tf];
Q2_tf_elem = [C2_tf; C2_tf*A2_tf];
P2_zpk_elem = [B2_zpk, A2_zpk*B2_zpk];
Q2_zpk_elem = [C2_zpk; C2_zpk*A2_zpk];

rzad_P2_tf_e = rank(P2_tf_elem)
rzad_P2_tf_f = rank(ctrb(A2_tf, B2_tf))
rzad_Q2_tf_e = rank(Q2_tf_elem)
rzad_Q2_tf_f = rank(obsv(A2_tf, C2_tf))

rzad_P2_zpk_e = rank(P2_zpk_elem)
rzad_P2_zpk_f = rank(ctrb(A2_zpk, B2_zpk))
rzad_Q2_zpk_e = rank(Q2_zpk_elem)
rzad_Q2_zpk_f = rank(obsv(A2_zpk, C2_zpk))

% podpunkt c - z punktu b dla ukladu V (petla bo rozmiar A moze wyjsc wiekszy niz 4)
n5_tf = length(A5_tf);
P5_tf_elem = [];
Q5_tf_elem = [];
for i = 0:n5_tf-1
    P5_tf_elem = [P5_tf_elem, (A5_tf^i)*B5_tf];
    Q5_tf_elem = [Q5_tf_elem; C5_tf*(A5_tf^i)];
end

n5_zpk = length(A5_zpk);
P5_zpk_elem = [];
Q5_zpk_elem = [];
for i = 0:n5_zpk-1
    P5_zpk_elem = [P5_zpk_elem, (A5_zpk^i)*B5_zpk];
    Q5_zpk_elem = [Q5_zpk_elem; C5_zpk*(A5_zpk^i)];
end

rzad_P5_tf_e = rank(P5_tf_elem)
rzad_P5_tf_f = rank(ctrb(A5_tf, B5_tf))
rzad_Q5_tf_e = rank(Q5_tf_elem)
rzad_Q5_tf_f = rank(obsv(A5_tf, C5_tf))

rzad_P5_zpk_e = rank(P5_zpk_elem)
rzad_P5_zpk_f = rank(ctrb(A5_zpk, B5_zpk))
rzad_Q5_zpk_e = rank(Q5_zpk_elem)
rzad_Q5_zpk_f = rank(obsv(A5_zpk, C5_zpk))