import numpy as np
import Config, Utilis

def select_elite(population, idx, rho):
    n = max(3, int(len(population)*rho))
    return population[idx[:n]]

def update_distribution(elite, covariance, alpha):
    mean = np.mean(elite, axis=0)
    covariance_curr = np.cov(elite, rowvar=False, ddof=0)
    covariance_new = (1-alpha)*covariance + alpha*covariance_curr
    return mean, covariance_new

def CES_loop(problem, start, seed=42, alpha=None, rho=None, N=None, limit=None, penalty=None):
    alpha = Config.C_ALPHA if alpha is None else alpha
    rho = Config.RHO_PAR if rho is None else rho
    N = Config.POP_PAR if N is None else N
    limit = Config.LOOP_ITER if limit is None else limit
    penalty = Config.PENALTY_COF[problem["name"]] if penalty is None else penalty
    if not problem["constrained"]:
        penalty = Config.BOUND_PENALTY
    rng = np.random.default_rng(seed)
    mean, covariance = Utilis.Init(problem, start)
    history, snapshots = [], {}
    for k in range(limit):
        factor = Utilis.covariance_factor(covariance)
        population, _ = Utilis.generate_population(mean, factor, rng, N)
        data = Utilis.Evaluate(problem, population, penalty)
        idx = np.argsort(data["values"])
        elite = select_elite(population, idx, rho)
        mean_new, covariance_new = update_distribution(elite, covariance, alpha)
        record = Utilis.Stats(problem, population, data, idx, k, history, mean, covariance)
        record["elite_mean_x1"], record["elite_mean_x2"] = mean_new
        history.append(record)
        stop = Utilis.Stop(history, limit)
        Utilis.snapshot(snapshots, history, population, data, stop)
        if stop:
            break
        mean, covariance = mean_new, covariance_new
    params = {"population": N, "limit": limit, "alpha": alpha, "rho": rho, "penalty_cof": penalty}
    return Utilis.Result(problem, "CEM", start, seed, params, history, snapshots, stop)
