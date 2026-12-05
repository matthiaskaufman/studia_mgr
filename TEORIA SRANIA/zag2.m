clear; clc; 

%układ II
A2 = [-1 0; 2 -4];
B2 = [5; 5];
C2 = [0 6];
D2 = 0;

%układ V 
A5 = [-0.1 0 0 0; 0 0 0 0; 0 0 0 0; 0 0 1 -0.5]; 
B5 = [1 0; 1 0; 0 1; 0 0;]; 
C5 = [3 0 2 0; 0 4 0 5];
D5 = 0; 

sys2 = ss(A2, B2, C2, D2);
sys5 = ss(A5, B5, C5, D5);

%transmitancja 
sys_tf2 = tf(sys2);
sys_tf5 = tf(sys5);

%zero biegun wzmocnienie 
sys_zpk2 = zpk(sys2);
sys_zpk5 = zpk(sys5);

%konwersja z powrotem transmitancja II i V
sys_k1_ss2 = ss(sys_tf2);
sys_k1_ss5 = ss(sys_tf5);

%konwersja z powrotem zpk II i V
sys_k2_ss2 = ss(sys_zpk2);
sys_k2_ss5 = ss(sys_zpk5);

[A2_tf, B2_tf, C2_tf, D2_tf]     = ssdata(sys_k1_ss2)
[A2_zpk, B2_zpk, C2_zpk, D2_zpk] = ssdata(sys_k2_ss2)

[A5_tf, B5_tf, C5_tf, D5_tf]     = ssdata(sys_k1_ss5)
[A5_zpk, B5_zpk, C5_zpk, D5_zpk] = ssdata(sys_k2_ss5)

%podpounkt c 

%elementarnie dla II 
P2_elem = [B2, A2*B2, (A2^2)*B2, (A2^3)*B2];
Q2_elem = [C2; C2*A2; C2*(A2^2); C2*(A2^3)];

%elementarnie dla V
P5_elem = [B5, A5*B5, (A5^2)*B5, (A5^3)*B5];
Q5_elem = [C5; C5*A5; C5*(A5^2); C5*(A5^3)];

%funkcyjnie dla II
P2_fun = ctrb(A2, B2);
Q2_fun = obsv(A2, C2);

%funkcyjnie dla V
P5_fun = ctrb(A5, B5);
Q5_fun = obsv(A5, C5);

%rzędy 

rzad_elem2 = rank(P2_elem)
rzad_fun2 = rank(P2_fun)
rzad_obs2 = rank(Q2_fun)
rzad_obs2e = rank(Q2_elem)

rzad_elem5 = rank(P5_elem)
rzad_fun5 = rank(P5_fun)
rzad_obs5 = rank(Q5_fun)
rzad_obs5e = rank(Q5_elem)


