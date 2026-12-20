MiI LAB 5 — STEROWANIE ROZMYTE SILNIKIEM DC

URUCHOMIENIE
1. Rozpakuj wszystkie pliki do jednego folderu i ustaw go jako Current Folder.
   Jesli folder nie zostanie rozpoznany automatycznie, wybierz go w oknie dialogowym.
   Poprawka v2: dziala bez wymuszania katalogu tymczasowego Live Editora.
2. W MATLAB R2025b lub nowszym, z Simulink i Fuzzy Logic Toolbox, uruchom
   MiI_LAB5_FUZZY.m lub MiI_LAB5_FUZZY.mlx (Run). Skrypt tworzy MiI_LAB5_Regulacja.slx, wykonuje
   symulacje, wyswietla wyniki i otwiera model. Model oryginalny nie jest zmieniany.
3. Przy ponownym uruchomieniu skrypt odtwarza wygenerowany MiI_LAB5_Regulacja.slx.
   Jesli chcesz zachowac reczne zmiany schematu, zapisz model pod inna nazwa.
4. Zgodnie z instrukcja projekt regulatora nalezy wykonac/zweryfikowac w GUI:
      FIS = readfis('Regulator_LAB5.fis');
      fuzzyLogicDesigner(FIS);
   Obejrzyj dwa wejscia, 5 funkcji przynaleznosci na kazde, 5 singletonow wyjscia,
   25 regul i Control Surface. Mozesz zmieniac reguly lub funkcje, a nastepnie
   wyeksportowac FIS do pliku Regulator_LAB5.fis (zastapic plik w folderze).
   Ponownie uruchom skrypt, zeby przetestowac zmodyfikowany regulator.
   Plik FIS zostal przygotowany programowo, nie przez GUI — ten krok wykonaj sam.

ZALEZNOSCI
ModelSilnika_MiI.slx i silnik.png to niezmienione pliki od prowadzacego.
Model dostarczono w R2025b Update 2. Wygenerowany schemat kopiuje oryginalny
podsystem, nie buduje zastepczego obiektu. Nie wymaga Control System Toolbox.

REGULATOR
Rozmyty PI, Sugeno rzedu 0; e = omega_ref - omega, de = (e(k)-e(k-1))/Ts.
Dwa wejscia normowane do [-1,1]: e/6 oraz de/35; obcinane do zakresu.
NB = negative big, NS = negative small, ZE = zero, PS = positive small,
PB = positive big. Funkcje trojkatne, centra -1, -0.5, 0, 0.5, 1.
Wyjscie z = znormalizowana szybkosc zmian napiecia, w [-1,1].
Reguly (wiersze: e; kolumny: de):
             NB  NS  ZE  PS  PB
        NB   NB  NB  NB  NS  ZE
        NS   NB  NB  NS  ZE  PS
        ZE   NB  NS  ZE  PS  PB
        PS   NS  ZE  PS  PB  PB
        PB   ZE  PS  PB  PB  PB
AND: iloczyn; wyjscie: srednia wazona singletonow.
Ut(k) = sat_0_400(Ut(k-1) + Ts*300*z(k)).
Pamietamy napiecie PO ograniczeniu, zeby nie kumulowac nadmiarowego sterowania.
Regulator nie zna momentu oporowego — reaguje tylko na uchyb i jego zmiane.

WARUNKI SYMULACJI (wybrane w Setup)
Uw=300 V, M0=6 N*m, zmiany 3–9 N*m, Ut=0–400 V, Ts=0.01 s,
solver ode4, krok 0.001 s, czas 24 s, predkosc zadana 12–60 rad/s.
Przyrost Ut maks. 3 V/probke (300 V/s w sensie dyskretnym); nie jest to
ciagly ogranicznik slew rate, napiecie jest podtrzymywane miedzy probkami.
Start w ustalonym punkcie pracy: omega0=30 rad/s, Iw0=1 A, It0=6/4.2 A,
Ut0=4.2*30+5*6/4.2 V. Zmienione sa tylko warunki poczatkowe kopii silnika.
Zalozenie napedu: idealne zrodlo napiecia umozliwia ujemny prad twornika
podczas hamowania (praca generatorowa); brak limitu pradu w instrukcji.

WYNIKI
Wykresy: predkosc zadana i rzeczywista, uchyb, moment, Ut i ograniczenia,
Delta Ut/Ts, prady, funkcje przynaleznosci i powierzchnia regulatora.
Skrypt wypisuje RMSE, MAE, max uchyb, zakres Ut i It, max szybkosc zmian Ut.
Podglad_kontrolny.png i Wyniki_kontrolne.txt pochodza z niezaleznego testu
rownan silnika i 25 regul FIS (Python, RK4, ten sam krok). Nie sa to wyniki
uruchomienia Simulinka. Nie dysponowano MATLAB-em w srodowisku tworzenia
paczki, wiec pierwszy Run w MATLAB-ie jest konieczny do weryfikacji integracji.

V3: oba bloki From Workspace maja Interpolate=off oraz
OutputAfterFinalValue=Holding final value (bez ekstrapolacji).
