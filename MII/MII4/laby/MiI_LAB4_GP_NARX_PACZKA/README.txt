LAB 4 / T4 — Modelowanie i identyfikacja
Procesy Gaussowskie — modelowanie systemów dynamicznych

URUCHOMIENIE
1. Rozpakuj wszystkie pliki do jednego folderu.
2. Ustaw ten folder jako Current Folder w MATLAB-ie.
3. Otwórz MiI_LAB4_GP_NARX.m lub MiI_LAB4_GP_NARX.mlx i wybierz Run.
   Są to dwa formaty tego samego kodu — nie trzeba uruchamiać obu.
4. Wymagany MATLAB ze Statistics and Machine Learning Toolbox (fitrgp, predict).
   Nie jest wymagany Simulink ani System Identification Toolbox.

UKŁAD KODU
Setup() — wczytanie danych, czas, początkowe hiperparametry, mnożnik SD.
model_estimation() — regresory, ARX/MNK, residua, T, K, uczenie GP-NARX.
model_testing() — predykcja jednokrokowa i rollout, MSE, pokrycie.
present_results() — tabela wyników oraz wykresy danych, residuów, predykcji,
  porównania MSE i pokrycia oraz dodatkowy wykres przestrzeni regresorów.

ODPOWIEDNIKI PUNKTÓW INSTRUKCJI
3: regression_creator — X=[y(k-1),u(k-1)], Y=y(k).
4: model_estimation — theta=X\Y, residua, sigma_e, T=-Tp/log(a), K=b/(1-a).
5: model_estimation — fitrgp, BasisFunction=none, RBF (squaredexponential),
   estymacja dokładna, jedna wspólna skala długości, bez standaryzacji.
   Początkowe parametry [ell; sigma_f]=[1;1], sigma_n=0.1; nie są zamrożone.
6: model_testing — predict(gp,Xtest) oraz Xtest*theta.
7: model_testing — pętla z własnym poprzednim wyjściem, znane wejście i y(1).
   MSE i pokrycie liczone dla k=2,...,500, względem pomiarów testowych.

WYNIKI KONTROLNE (obliczone niezależnie w Pythonie, na dostarczonym MAT)
Tp=1 s, po 500 próbek uczących i testowych, 499 równań treningowych.
a=0.819487, b=0.367161, T=5.023190 s, K=2.033985, sigma_e=0.068465.
ARX MSE one-step=0.004687194; rollout=0.015176322.
Niezależna optymalizacja GP dała orientacyjnie sigma_n=0.06858,
MSE one-step=0.004679, rollout=0.015207, pokrycie 95.79% i 73.95%.
Te wartości GP są tylko orientacyjne: optymalizator kontrolny zatrzymał się
z ostrzeżeniem numerycznym mimo zgodności wyników z dwóch startów.
MATLAB fitrgp może dobrać inne hiperparametry i dać inne wyniki.

INTERPRETACJA
W one-step model korzysta z rzeczywistego poprzedniego pomiaru.
W rollout poprzednia predykcja staje się regresorem, więc błąd może narastać.
SD z predict opisuje niepewność NOWEGO pomiaru (z uwzględnieniem szumu),
a w rollout jest obliczane warunkowo dla pojedynczej przewidywanej wartości
regresora. Nie propagujemy niepewności poprzednich kroków. Z tego względu
pasmo rollout nie jest pełnym przedziałem predykcji wielokrokowej.
W testach zakres regresorów jest szerszy niż w treningu — dodatkowo GP
może działać w ekstrapolacji. Pokrycie ±2SD nie jest gwarancją 95.45%.

WERYFIKACJA
Skrypt przygotowano na podstawie oficjalnej instrukcji MiI_GP_II.pdf.
Sprawdzono strukturę MAT, niezależne obliczenia oraz zgodność kodu z instrukcją.
Brak MATLAB-a w środowisku przygotowania: nie wykonano Run w MATLAB-ie.
MLX utworzono z formatu wcześniejszego Live Script; sprawdzono jego strukturę
ZIP/XML i zgodność tekstu kodu z .m, ale nie otwarcie w Live Editorze.
W razie problemu z MLX użyj identycznego pliku .m.
Dokumentacja: https://www.mathworks.com/help/stats/fitrgp.html
https://www.mathworks.com/help/stats/regressiongp.predict.html
