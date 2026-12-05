clear; clc; 

A = [0 1 0; 0 0 1; -3 -9 -4];
B = [0; 0; 5;];
C = [1 0 0];
D = 0;

sys = ss(A, B, C, D);

sys_tf = tf(sys);
num = sys_tf.Numerator;
den = sys_tf.Denominator;

sys_zpk = zpk(sys);
[z, p, k] = zpkdata(sys_zpk, 'v'); 

sys_ss_tf  = ss(sys_tf);
sys_ss_zpk = ss(sys_zpk);

[A_tf, B_tf, C_tf, D_tf]     = ssdata(sys_ss_tf);
[A_zpk, B_zpk, C_zpk, D_zpk] = ssdata(sys_ss_zpk);

disp('=== Konwersja z TF do przestrzeni stanu ===')
sys_ss_tf = ss(sys_tf)

disp('=== Konwersja z ZPK do przestrzeni stanu ===')
sys_ss_zpk = ss(sys_zpk)

%elementarnie dla c
P_elem = [B, A*B, (A^2)*B];
Q_elem = [C; C*A; C*(A^2)];

%funkcje ctrb i obsv dla c
P_ctrb = ctrb(A, B);
Q_obsv = obsv(A, C);

rzad_P_elemc = rank(P_elem)
rzad_Q_elemc = rank(Q_elem)
rzad_Pc = rank(P_ctrb)   
rzad_Qc = rank(Q_obsv)

%elementarnie dla d 
P_d_elem = [B_tf, A_tf*B_tf, (A_tf^2)*B_tf];
Q_d_elem = [C_tf; C_tf*A_tf; C_tf*(A_tf^2)];

%funkcje dla d
P_d_ctrb = ctrb(A_tf, B_tf);
Q_d_obsv = obsv(A_tf, C_tf);

rzad_P_elemd = rank(P_d_elem)
rzad_Q_elemd = rank(Q_d_elem)
rzad_Pd = rank(P_d_ctrb)   
rzad_Qd = rank(Q_d_obsv)   