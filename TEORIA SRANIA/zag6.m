clear; clc;

% dane z pliku P00 dla ZPK3
L = 0.0006;
R = 1.40;
kB = 0.00867;
JM = 0.00095;
bM = 0.000015;
kT = 0.49428;
n = 200;
JL = 0.11298;
bL = 0.05649;

% jakby prowadzacy chcial przeliczenie z deg/s na rad/s to odkomentuj ponizsze 3 linijki:
% kB = kB * 180 / pi;
% bM = bM * 180 / pi;
% bL = bL * 180 / pi;

J = JM + JL/(n^2);
b = bM + bL/(n^2);

a2 = (L*b + R*J)/(L*J);
a1 = (R*b + kT*kB)/(L*J);
b0 = kT/(n*L*J);

% podpunkt a - modele w przestrzeni stanu
% przypadek i (wyjscie theta_L)
A = [0 1 0;
     0 0 1;
     0 -a1 -a2];
B = [0; 0; b0];
C1 = [1 0 0];
D = 0;

% przypadek ii (wyjscie omega_L)
C2 = [0 1 0];

sys1 = ss(A, B, C1, D);
sys2 = ss(A, B, C2, D);

% podpunkt b - diagonalna postac kanoniczna dla przypadku i
[Tdcf, E] = eig(A);
Adcf = inv(Tdcf)*A*Tdcf
Bdcf = inv(Tdcf)*B
Cdcf1 = C1*Tdcf
Ddcf = D

% od razu Cdcf dla przypadku ii (do wnioskow w podpunkcie f)
Cdcf2 = C2*Tdcf

% podpunkt c - sterowalnosc (A i B sa takie same dla obu przypadkow)
P = ctrb(A, B)
rzad_P = rank(P)
det_P = det(P)

% podpunkt d - kanoniczna postac sterowalnosci (wzory z dodatku 1)
wiel = poly(A);
P_ccf_inv = [wiel(3) wiel(2) 1;
             wiel(2) 1       0;
             1       0       0];
T_ccf = P * P_ccf_inv;

A_ccf = inv(T_ccf)*A*T_ccf
B_ccf = inv(T_ccf)*B
C1_ccf = C1*T_ccf
C2_ccf = C2*T_ccf

% podpunkt e - obserwowalnosc
Q1 = obsv(A, C1)
rzad_Q1 = rank(Q1)

Q2 = obsv(A, C2)
rzad_Q2 = rank(Q2)

% sprawdzenie skracania zera z biegunem w transmitancji dla ii
H1 = tf(sys1)
H2 = tf(sys2)

% podpunkt f - kanoniczna postac obserwowalnosci
Q_ocf = [wiel(3) wiel(2) 1;
         wiel(2) 1       0;
         1       0       0];

% dla przypadku i
T_ocf1 = inv(Q_ocf * Q1);
A_ocf1 = inv(T_ocf1)*A*T_ocf1
B_ocf1 = inv(T_ocf1)*B
C_ocf1 = C1*T_ocf1

% dla przypadku ii
if rank(Q2) == length(A)
    T_ocf2 = inv(Q_ocf * Q2);
    A_ocf2 = inv(T_ocf2)*A*T_ocf2
    B_ocf2 = inv(T_ocf2)*B
    C_ocf2 = C2*T_ocf2
else
    disp('Przypadek ii jest nieobserwowalny - postac OCF nie istnieje')
end