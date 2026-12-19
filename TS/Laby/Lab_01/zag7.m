clear; clc;

A = [-1 0; 0 -2];
B = [1; sqrt(2)];
C = [1 -sqrt(2)/2];
D = 0;

sys = ss(A, B, C, D);

% podpunkt a - transmitancja
H = tf(sys)

% podpunkt b - postac diagonalna
[Tdcf, E] = eig(A);
Adcf = inv(Tdcf)*A*Tdcf
Bdcf = inv(Tdcf)*B
Cdcf = C*Tdcf
Ddcf = D

% podpunkt c - sterowalnosc
P = ctrb(A, B)
rzad_P = rank(P)

% podpunkt d - kanoniczna postac sterowalnosci (wzory z dodatku 1)
wiel = poly(A);
P_ccf_inv = [wiel(2) 1; 1 0];
T_ccf = P * P_ccf_inv;

A_ccf = inv(T_ccf)*A*T_ccf
B_ccf = inv(T_ccf)*B
C_ccf = C*T_ccf
D_ccf = D

% podpunkt e - obserwowalnosc
Q = obsv(A, C)
rzad_Q = rank(Q)

% podpunkt f - kanoniczna postac obserwowalnosci (wzory z dodatku 1)
Q_ocf = [wiel(2) 1; 1 0];
T_ocf = inv(Q_ocf * Q);

A_ocf = inv(T_ocf)*A*T_ocf
B_ocf = inv(T_ocf)*B
C_ocf = C*T_ocf
D_ocf = D