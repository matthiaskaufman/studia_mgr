clear; clc; 

A = [0 1 0; 0 0 1; -3 -9 -4];
B = [0; 0; 5];
C = [1 0 0];
D = 0;

sys = ss(A, B, C, D);

% podpunkt d
sys_tf = tf(sys);
[num, den] = tfdata(sys_tf, 'v');

sys_zpk = zpk(sys);
[z, p, k] = zpkdata(sys_zpk, 'v'); 

% nowe systemy z danych
sys_tf_nowy = tf(num, den);
sys_zpk_nowy = zpk(z, p, k);

disp('=== Konwersja z TF do przestrzeni stanu ===')
sys_ss_tf = ss(sys_tf_nowy)

disp('=== Konwersja z ZPK do przestrzeni stanu ===')
sys_ss_zpk = ss(sys_zpk_nowy)

[A_tf, B_tf, C_tf, D_tf] = ssdata(sys_ss_tf);
[A_zpk, B_zpk, C_zpk, D_zpk] = ssdata(sys_ss_zpk);

% podpunkt e - elementarnie dla c
P_elem = [B, A*B, (A^2)*B];
Q_elem = [C; C*A; C*(A^2)];

% funkcje ctrb i obsv dla c
P_ctrb = ctrb(A, B);
Q_obsv = obsv(A, C);

rzad_P_elemc = rank(P_elem)
rzad_Q_elemc = rank(Q_elem)
rzad_Pc = rank(P_ctrb)   
rzad_Qc = rank(Q_obsv)

% elementarnie dla d (tf)
P_tf_elem = [B_tf, A_tf*B_tf, (A_tf^2)*B_tf];
Q_tf_elem = [C_tf; C_tf*A_tf; C_tf*(A_tf^2)];

P_tf_ctrb = ctrb(A_tf, B_tf);
Q_tf_obsv = obsv(A_tf, C_tf);

rzad_P_tf_elem = rank(P_tf_elem)
rzad_Q_tf_elem = rank(Q_tf_elem)
rzad_P_tf = rank(P_tf_ctrb)   
rzad_Q_tf = rank(Q_tf_obsv)

% elementarnie dla d (zpk)
P_zpk_elem = [B_zpk, A_zpk*B_zpk, (A_zpk^2)*B_zpk];
Q_zpk_elem = [C_zpk; C_zpk*A_zpk; C_zpk*(A_zpk^2)];

P_zpk_ctrb = ctrb(A_zpk, B_zpk);
Q_zpk_obsv = obsv(A_zpk, C_zpk);

rzad_P_zpk_elem = rank(P_zpk_elem)
rzad_Q_zpk_elem = rank(Q_zpk_elem)
rzad_P_zpk = rank(P_zpk_ctrb)   
rzad_Q_zpk = rank(Q_zpk_obsv)