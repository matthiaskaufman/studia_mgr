# Metody optymalizacji – projekt 15

Cross-Entropy Method (CEM, w kodzie zachowano nazwę pliku CES.py) oraz Natural Evolution Strategies (NES, wariant xNES).

## Uruchomienie

Python 3.10+ (projekt sprawdzony z Pythonem dostępnym w środowisku testowym). W terminalu, w katalogu projektu:

```bash
python -m pip install -r requirements.txt
python main.py
```

Wszystkie ustawienia znajdują się w Config.py. Domyślne wykonanie uruchamia CEM i NES dla trzech funkcji, z ograniczeniami i bez, dla trzech punktów początkowych i dwóch ziaren losowości. Dodatkowo wykonuje po pięć wariantów parametrów każdego algorytmu, a w zadaniach ograniczonych po dwa warianty współczynnika kary, zachowując ten sam pierwszy start i seed (144 przebiegi łącznie). Eksport i wykresy można wyłączyć przez SAVE_CSV, SAVE_PLOTS i SHOW_PLOTS. W celu skrócenia testu ustaw PARAMETER_STUDY = False, SEEDS = (42,) lub ogranicz FUNCTIONS.

## Struktura

| Plik | Zawartość |
|---|---|
| Config.py | Parametry wspólne, parametry metod, starty, seedy, eksperymenty i eksport |
| Definitions.py | Funkcje celu, ograniczenia i rozwiązania referencyjne |
| CES.py | CEM: elita, średnia i wygładzana pełna kowariancja |
| NES.py | xNES: ranking, gradient naturalny średniej i macierzy, aktualizacja wykładnicza |
| Utilis.py | Inicjalizacja, próbkowanie, ocena, rzutowanie, statystyki, warunki stopu, CSV i wykresy |
| main.py | Uruchamianie obu metod, eksperymenty i wizualizacja |
| test_project.py | Testy definicji, rzutowania, dopuszczalności i działania metod |

## Algorytmy i ograniczenia

CEM pozostaje zgodny z dotychczasową koncepcją: aktualizacja średniej na podstawie elity, kowariancja pełna z wygładzaniem od pierwszej iteracji. NES wykorzystuje naturalny gradient dla wielowymiarowego rozkładu normalnego z pełną kowariancją oraz funkcję użyteczności zależną od rankingu ocen osobników. Nie korzysta z pochodnych funkcji celu; gradient ograniczenia jest używany wyłącznie w module rzutowania.

Punkty są losowane z rozkładu normalnego. Dla Camel i Himmelblaua zakres [-5,5]^2 jest traktowany jako dziedzina analizy: próbki poza nim są naprawiane i otrzymują karę za odległość. W Rosenbrocku zakres [-5,10] określa start i podstawowy zakres wizualizacji, nie jest dodatkowym ograniczeniem dziedziny.

Przy włączonych ograniczeniach funkcja Evaluate wyznacza punkt dopuszczalny metodą iteracyjnego przesunięcia wzdłuż gradientu ograniczenia (różnice centralne). W przypadku nierówności naprawa dotyczy tylko naruszających ją próbek. Przy jednoczesnym ograniczeniu i granicach pudełkowych stosowane są naprzemienne korekty; nie gwarantują one najbliższego rzutu euklidesowego na przecięcie dowolnych zbiorów. Funkcja celu jest obliczana dopiero dla punktu naprawionego. Dla Rosenbrocka ostatni krok dokładnie wymusza x2 = 1.5 - 0.5*x1, z kontrolą zerowej wartości ograniczenia przed ewaluacją. Wersja ta nie oblicza Rosenbrocka poza prostą (również przy wykresie przypadku ograniczonego, na którym użyto wartości funkcji wzdłuż prostej zamiast konturu nieznanej funkcji).

Ocena = f(punkt dopuszczalny) + lambda * odległość^2. Oryginalne próbki uczestniczą w aktualizacji rozkładu. Wynik zwracany jest jako punkt naprawiony, z osobną oceną, wartością celu, resztą ograniczenia i odległością od surowej próbki.

Ograniczenia: Rosenbrock 1.5-0.5*x1-x2 = 0, Camel x1^2+x2^2 <= 1, Himmelblau x1+x2 >= 6. Dla ograniczonego Himmelblaua rozwiązanie referencyjne [3.320457500314409, 2.679542499685591], f = 19.56975828530824, wyznaczono niezależnie przez analizę brzegów zbioru; nie jest używane do sterowania algorytmem. Na prostej x2=6-x1 funkcja przyjmuje postać 2*x1^4-24*x1^3+170*x1^2-628*x1+866. W dziedzinie dopuszczalnej minimum tej funkcji na segmencie jest niższe od wartości na pozostałych brzegach, a wewnątrz nie ma punktu stacjonarnego.

Warunki stopu: limit iteracji, zanik odchyleń standardowych, stagnacja najlepszego historycznego wyniku w oknie czasowym po zmniejszeniu rozproszenia poniżej STAG_SIGMA. Takie dodatkowe zabezpieczenie pozwala kontynuować eksplorację mimo chwilowego braku poprawy. NFE liczy ewaluacje funkcji celu dla osobników, nie koszty funkcji ograniczenia, rzutowania ani wizualizacji. Sukces jest oceniany po zakończeniu względem znanego rozwiązania referencyjnego, przy tolerancji SUCCESS_TOL i FEAS_TOL; nie jest warunkiem stopu.

## Wyniki

W katalogu wyniki/:
- summary.csv: jeden wiersz na przebieg, parametry, start, seed, wynik, NFE i warunek stopu.
- history.csv: historia iteracji z nazwanymi polami, identyfikatorem run_id i danymi do dalszej analizy.
- wykresy PNG: porównanie startów, wpływ parametrów, CEM/NES, trajektorie, rzeczywiście wylosowane populacje (zaznaczone także ich naprawione punkty) i statystyki.

best_value oznacza ocenę łącznie z karą, best_objective oznacza samą funkcję celu dla tego samego osobnika; min_objective to najlepsza wartość funkcji celu w całej aktualnej populacji, niezależnie od kary. W podsumowaniu x1/x2 opisują punkt dopuszczalny najlepiej ocenionego osobnika. Wszystkie przebiegi są zachowane, również nieudane; nie ma ukrytych restartów. Odległość od minimum dla Himmelblaua bez ograniczeń liczona jest do najbliższego z czterech znanych minimów.

Do późniejszych analiz można przesyłać oba CSV. Do usunięcia eksportu wystarczy wyłączyć SAVE_CSV. Wykresy korzystają z tych samych danych w pamięci, więc CSV nie jest im potrzebny.

## Testy

```bash
python -m unittest test_project
```

Sprawdzenie zbieżności dla wybranych startów i ziaren nie stanowi gwarancji odnalezienia minimum globalnego dla wszystkich możliwych inicjalizacji.
