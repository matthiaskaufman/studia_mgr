import numpy as np
import Config, Utilis


def rank_weights(N):
    ranks = np.arange(1, N+1)
    weights = np.maximum(0, np.log(N/2+1)-np.log(ranks))
    return weights/np.sum(weights)-1/N


def natural_gradient(samples, idx, weights):
    samples = samples[idx]
    grad_mean = weights @ samples
    grad_cov = (samples.T*weights) @ samples - np.sum(weights)*np.eye(samples.shape[1])
    return grad_mean, grad_cov


def update_distribution(mean, factor, grad_mean, grad_cov, eta_mean, eta_cov):
    mean_new = mean + eta_mean*(factor @ grad_mean)
    values, vectors = np.linalg.eigh(grad_cov)
    exponential = (vectors*np.exp(eta_cov*values/2)) @ vectors.T
    factor_new = factor @ exponential
    return mean_new, factor_new


def NES_loop(problem, start, seed=42, eta_mean=None, eta_cov=None, N=None, limit=None, penalty=None):
    eta_mean = Config.NES_ETA_MEAN if eta_mean is None else eta_mean
    eta_cov = Config.NES_ETA_COV if eta_cov is None else eta_cov
    N = Config.POP_PAR if N is None else N
    limit = Config.LOOP_ITER if limit is None else limit
    penalty = Config.PENALTY_COF[problem["name"]] if penalty is None else penalty
    if not problem["constrained"]:
        penalty = Config.BOUND_PENALTY
    rng = np.random.default_rng(seed)
    mean, covariance = Utilis.Init(problem, start)
    factor = Utilis.covariance_factor(covariance)
    weights = rank_weights(N)
    history, snapshots = [], {}
    for k in range(limit):
        population, samples = Utilis.generate_population(mean, factor, rng, N)
        data = Utilis.Evaluate(problem, population, penalty)
        idx = np.argsort(data["values"])
        covariance = factor @ factor.T
        history.append(Utilis.Stats(problem, population, data, idx, k, history, mean, covariance))
        stop = Utilis.Stop(history, limit)
        Utilis.snapshot(snapshots, history, population, data, stop)
        if stop:
            break
        grad_mean, grad_cov = natural_gradient(samples, idx, weights)
        mean, factor = update_distribution(mean, factor, grad_mean, grad_cov, eta_mean, eta_cov)
    params = {"population": N, "limit": limit, "eta_mean": eta_mean, "eta_cov": eta_cov, "penalty_cof": penalty}
    return Utilis.Result(problem, "NES", start, seed, params, history, snapshots, stop)
