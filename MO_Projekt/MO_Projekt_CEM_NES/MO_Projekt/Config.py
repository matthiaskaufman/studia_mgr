FUNCTIONS = ("Rb", "Camel", "Himmelblau")
CONSTRAINT_MODES = (False, True)

POP_PAR = 1000
LOOP_ITER = 600
STAG_ITER = 120
STAG_COND = 1e-8
VANISH_DIS = 1e-6
STAG_SIGMA = 1e-3

C_ALPHA = 0.2
RHO_PAR = 0.3
NES_ETA_MEAN = 1.0
NES_ETA_COV = 0.5
COV_FLOOR = 1e-16

PENALTY_COF = {"Rb": 100.0, "Camel": 100.0, "Himmelblau": 100.0}
BOUND_PENALTY = 100.0
GRAD_STEP = 1e-5
REPAIR_TOL = 1e-11
REPAIR_ITER = 80
FEAS_TOL = 1e-8
SUCCESS_TOL = 1e-6

START_POINTS = {
    "Rb": ((-5.0, 10.0), (0.0, 0.0), (2.5, 2.5)),
    "Camel": ((-5.0, 5.0), (0.5, -0.5), (2.0, 2.0)),
    "Himmelblau": ((-5.0, 5.0), (3.0, 3.0), (0.0, 0.0))
}
START_SIGMA_SCALE = 0.5
SEEDS = (42, 43)
PARAMETER_STUDY = True
CES_VARIANTS = ({"alpha": 0.1}, {"alpha": 0.4}, {"rho": 0.15}, {"rho": 0.5}, {"N": 250})
NES_VARIANTS = ({"eta_cov": 0.25}, {"eta_cov": 0.75}, {"eta_mean": 0.5}, {"eta_mean": 1.5}, {"N": 250})
PENALTY_VARIANTS = ({"penalty": 10.0}, {"penalty": 1000.0})

SNAPSHOTS = (0, 5, 20, 50, 100, 200, 400)
PLOT_GRID = 250
PLOT_DPI = 140
SAVE_CSV = True
SAVE_PLOTS = True
SHOW_PLOTS = False
OUTPUT_DIR = "wyniki"
