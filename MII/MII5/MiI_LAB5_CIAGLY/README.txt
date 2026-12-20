1. Rozpakuj paczke i ustaw folder jako Current Folder MATLAB.
2. Uruchom zbuduj_model.m tylko raz. Utworzy MiI_LAB5_Ciagly.slx.
3. Przy kolejnych uruchomieniach wykonaj zadanie.m, otworz SLX i nacisnij Run.
4. FIS mozna edytowac przez fuzzyLogicDesigner(FIS); po edycji zapisz plik FIS.
Model nie ma wlasnego workspace z kopiami parametrow. Zmiany w zadanie.m
sa uwzgledniane po ponownym uruchomieniu skryptu. Nie ma automatycznych wykresow.
Regulator: e, filtrowane de/dt = s/(Tf*s+1), FIS, gain rate, integrator ograniczony.
Tf=0.02 s to dodatkowy parametr projektowy. Wejscia sa tablicami czasu i wartosci,
z powtorzonym czasem w punktach skoku i interpolacja liniowa pomiedzy nimi.
Nie testowano w MATLAB/Simulink w tym srodowisku.
