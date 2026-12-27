import csv
from pathlib import Path
import numpy as np
import matplotlib.pyplot as plot
import Config


def meshgrid(x_min, x_max, y_min, y_max, N):
    return np.meshgrid(np.linspace(x_min, x_max, N), np.linspace(y_min, y_max, N))


def Init(problem, start):
    low, high = problem["limits"]
    mean = np.array(start, dtype=float)
    sigma = (high-low)*Config.START_SIGMA_SCALE
    return mean, np.eye(len(mean))*sigma**2


def covariance_factor(covariance):
    values, vectors = np.linalg.eigh(covariance)
    return (vectors*np.sqrt(np.maximum(values, Config.COV_FLOOR))) @ vectors.T


def generate_population(mean, factor, rng, N):
    samples = rng.standard_normal((N, len(mean)))
    return mean + samples @ factor.T, samples


def gradient(function, population):
    derivatives = []
    for i in range(population.shape[1]):
        step = np.zeros(population.shape[1])
        step[i] = Config.GRAD_STEP
        derivatives.append((function(*(population+step).T)-function(*(population-step).T))/(2*Config.GRAD_STEP))
    return np.column_stack(derivatives)


def constraint_violation(problem, points):
    if not problem["constrained"]:
        return np.zeros(len(points))
    g = problem["constraint"](*points.T)
    return np.abs(g) if problem["kind"] == "eq" else np.maximum(g, 0)


def clip_bounds(problem, points):
    if problem["bounded"]:
        return np.clip(points, *problem["limits"])
    return points.copy()


def project(problem, population):
    points = clip_bounds(problem, population)
    if not problem["constrained"]:
        return points
    function = problem["constraint"]
    for _ in range(Config.REPAIR_ITER):
        active = constraint_violation(problem, points) > Config.REPAIR_TOL
        if not np.any(active):
            break
        sample = points[active]
        g = function(*sample.T)
        grad = gradient(function, sample)
        norm = np.sum(grad**2, axis=1)
        if np.any(norm <= 1e-24):
            raise ValueError("Zerowy gradient podczas rzutowania.")
        points[active] = sample - (g/norm)[:, None]*grad
        points = clip_bounds(problem, points)
    if problem["exact"] is not None:
        points = problem["exact"](points)
    if np.any(constraint_violation(problem, points) > Config.FEAS_TOL):
        raise ValueError("Rzutowanie nie osiągnęło tolerancji ograniczenia.")
    return points


def Evaluate(problem, population, penalty):
    points = project(problem, population)
    distance = np.linalg.norm(points-population, axis=1)
    g = problem["constraint"](*population.T) if problem["constrained"] else np.zeros(len(population))
    if problem["constrained"] and problem["kind"] == "eq":
        if np.any(problem["constraint"](*points.T) != 0):
            raise ValueError("Punkt poza zbiorem dopuszczalnym.")
    objective = problem["function"](*points.T)
    values = objective + penalty*distance**2
    return {"values": values, "objective": objective, "points": points, "g": g,
            "distance": distance, "residual": constraint_violation(problem, points)}


def nearest_minimum(problem, sample):
    return float(np.min(np.linalg.norm(problem["minima"]-sample, axis=1)))


def Stats(problem, population, data, idx, k, previous, mean, covariance):
    best = idx[0]
    sample = population[best]
    point = data["points"][best]
    mean_vector = np.mean(population, axis=0)
    sigma = np.std(population, axis=0)
    corr = np.corrcoef(population, rowvar=False)[0, 1] if np.all(sigma > 0) else np.nan
    record = {
        "iteration": k, "nfe": (k+1)*len(population),
        "best_value": float(data["values"][best]),
        "best_objective": float(data["objective"][best]),
        "min_objective": float(np.min(data["objective"])),
        "best_x1": sample[0], "best_x2": sample[1],
        "projected_x1": point[0], "projected_x2": point[1],
        "mean_x1": mean_vector[0], "mean_x2": mean_vector[1],
        "distribution_x1": mean[0], "distribution_x2": mean[1],
        "sigma1": sigma[0], "sigma2": sigma[1], "correlation": corr,
        "cov11": covariance[0, 0], "cov12": covariance[0, 1], "cov22": covariance[1, 1],
        "constraint_g": data["g"][best], "distance": data["distance"][best],
        "constraint_residual": data["residual"][best],
        "penalty": data["values"][best]-data["objective"][best],
        "objective_gap": max(0.0, data["objective"][best]-problem["reference"])
    }
    record["best_so_far"] = min(record["best_value"], previous[-1]["best_so_far"]) if previous else record["best_value"]
    record["best_objective_so_far"] = min(record["min_objective"], previous[-1]["best_objective_so_far"]) if previous else record["min_objective"]
    return record


def Stop(history, limit):
    current = history[-1]
    sigma = max(current["sigma1"], current["sigma2"])
    if current["iteration"]+1 >= limit:
        return "limit"
    if sigma < Config.VANISH_DIS:
        return "sigma"
    if len(history) > Config.STAG_ITER and sigma < Config.STAG_SIGMA:
        improvement = history[-Config.STAG_ITER-1]["best_so_far"] - current["best_so_far"]
        if improvement < Config.STAG_COND:
            return "stagnacja"
    return None


def snapshot(snapshots, history, population, data, stop):
    k = history[-1]["iteration"]
    if k in Config.SNAPSHOTS or stop:
        snapshots[k] = {"population": population.copy(), "points": data["points"].copy()}


def Result(problem, algorithm, start, seed, params, history, snapshots, stop):
    best = min(history, key=lambda row: row["best_value"])
    point = np.array([best["projected_x1"], best["projected_x2"]])
    distance = nearest_minimum(problem, point)
    summary = {
        "algorithm": algorithm, "function": problem["name"],
        "constrained": problem["constrained"], "seed": seed,
        "start_x1": start[0], "start_x2": start[1], **params,
        "iterations": len(history), "nfe": history[-1]["nfe"],
        "stop": stop, "best_iteration": best["iteration"],
        "best_value": best["best_value"], "objective": best["best_objective"],
        "min_objective_seen": history[-1]["best_objective_so_far"],
        "reference": problem["reference"], "gap": best["objective_gap"],
        "x1": point[0], "x2": point[1], "raw_x1": best["best_x1"], "raw_x2": best["best_x2"],
        "distance_to_minimum": distance, "constraint_g": best["constraint_g"],
        "repair_distance": best["distance"], "constraint_residual": best["constraint_residual"],
        "success": bool(best["objective_gap"] <= Config.SUCCESS_TOL and best["constraint_residual"] <= Config.FEAS_TOL)
    }
    return {"summary": summary, "history": history, "snapshots": snapshots}


def write_csv(path, rows):
    if not rows:
        return
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    fields = list(dict.fromkeys(key for row in rows for key in row))
    with path.open("w", newline="", encoding="utf-8-sig") as file:
        writer = csv.DictWriter(file, fieldnames=fields)
        writer.writeheader()
        writer.writerows(rows)


def export_csv(results, directory):
    summaries = []
    history = []
    for i, result in enumerate(results):
        summary = {"run_id": i, **result["summary"]}
        summaries.append(summary)
        history.extend({"run_id": i, "algorithm": summary["algorithm"], "function": summary["function"],
                        "constrained": summary["constrained"], "seed": summary["seed"],
                        "variant": summary["variant"], **row} for row in result["history"])
    write_csv(Path(directory)/"summary.csv", summaries)
    write_csv(Path(directory)/"history.csv", history)


def contour(ax, problem):
    low, high = problem["limits"]
    X, Y = meshgrid(low, high, low, high, Config.PLOT_GRID)
    if problem["constrained"] and problem["kind"] == "eq":
        x = np.linspace(low, high, 600)
        y = problem["curve"](x)
        z = problem["function"](x, y)
        ax.plot(x, y, color="gray", lw=1.0)
        ax.scatter(x, y, c=np.log10(np.maximum(z, 1e-12)), s=7, cmap="viridis")
    else:
        Z = problem["function"](X, Y)
        ax.contour(X, Y, np.log10(np.maximum(Z, 1e-12)), levels=20, colors="gray", linewidths=.6, alpha=.7)
        if problem["constrained"]:
            G = problem["constraint"](X, Y)
            ax.contourf(X, Y, (G <= 0).astype(float), levels=[.5, 1.5], colors=["#9ad7b0"], alpha=.25)
            ax.contour(X, Y, G, levels=[0], colors=["#27844d"], linewidths=1.6)
    ax.scatter(*problem["minima"].T, marker="*", color="black", s=95, zorder=6)
    ax.set(xlim=(low, high), ylim=(low, high), xlabel="x1", ylabel="x2")
    ax.set_aspect("equal", adjustable="box")


def save_figure(fig, path):
    fig.tight_layout()
    if Config.SAVE_PLOTS:
        Path(path).parent.mkdir(parents=True, exist_ok=True)
        fig.savefig(path, dpi=Config.PLOT_DPI)
    if Config.SHOW_PLOTS:
        plot.show()
    plot.close(fig)


def run_label(result):
    s = result["summary"]
    return f'{s["algorithm"]} | {s["variant"]} | ({s["start_x1"]:g}, {s["start_x2"]:g}) | seed {s["seed"]}'


def plot_convergence(results, directory):
    fig, axes = plot.subplots(1, 2, figsize=(13, 5))
    for result in results:
        h = result["history"]
        nfe = [r["nfe"] for r in h]
        gap = np.maximum(np.array([r["best_objective_so_far"] for r in h])-result["summary"]["reference"], 1e-16)
        score = np.maximum(np.array([r["best_so_far"] for r in h])-result["summary"]["reference"], 1e-16)
        axes[0].semilogy(nfe, gap, label=run_label(result))
        axes[1].semilogy(nfe, score)
    for ax, title in zip(axes, ("Najlepsza wartość funkcji celu", "Najlepsza ocena z karą")):
        ax.set(xlabel="NFE", ylabel="Różnica względem optimum", title=title)
        ax.grid(alpha=.25)
    axes[0].legend(fontsize=7)
    save_figure(fig, Path(directory)/"zbieznosc.png")


def plot_path(problem, result, directory):
    fig, ax = plot.subplots(figsize=(7, 6))
    contour(ax, problem)
    h = result["history"]
    ax.plot([r["mean_x1"] for r in h], [r["mean_x2"] for r in h], color="#2462aa", lw=1.4, label="Średnia populacji")
    ax.scatter([r["projected_x1"] for r in h], [r["projected_x2"] for r in h], s=9, alpha=.6, color="#e78b24", label="Najlepszy punkt dopuszczalny")
    s = result["summary"]
    ax.scatter(s["x1"], s["x2"], color="#c33434", s=60, marker="x", zorder=7, label="Wynik")
    ax.set_title(run_label(result))
    ax.legend(fontsize=8, loc="best")
    save_figure(fig, Path(directory)/"sciezka.png")


def plot_population(problem, result, directory):
    snapshots = result["snapshots"]
    keys = list(snapshots)
    if len(keys) > 6:
        keys = [keys[i] for i in np.linspace(0, len(keys)-1, 6, dtype=int)]
    fig, axes = plot.subplots(2, 3, figsize=(12, 8))
    for ax, k in zip(axes.flat, keys):
        contour(ax, problem)
        points = snapshots[k]["population"]
        ax.scatter(*points.T, s=5, alpha=.35, color="#2866ab")
        if problem["constrained"]:
            ax.scatter(*snapshots[k]["points"].T, s=3, alpha=.35, color="#e78b24")
        ax.set_title(f"Iteracja {k}")
    for ax in list(axes.flat)[len(keys):]:
        ax.axis("off")
    fig.suptitle(run_label(result))
    save_figure(fig, Path(directory)/"populacja.png")


def plot_stats(problem, result, directory):
    h = result["history"]
    k = [r["iteration"] for r in h]
    fig, axes = plot.subplots(1, 3, figsize=(13, 4))
    axes[0].semilogy(k, np.maximum([r["sigma1"] for r in h], 1e-16), label="sigma1")
    axes[0].semilogy(k, np.maximum([r["sigma2"] for r in h], 1e-16), label="sigma2")
    axes[0].legend()
    axes[0].set_title("Rozproszenie")
    axes[1].plot(k, [r["correlation"] for r in h])
    axes[1].set(ylim=(-1.05, 1.05), title="Korelacja")
    axes[2].semilogy(k, np.maximum([r["distance"] for r in h], 1e-16))
    axes[2].set_title("Odległość od zbioru")
    for ax in axes:
        ax.set_xlabel("Iteracja")
        ax.grid(alpha=.25)
    fig.suptitle(run_label(result))
    save_figure(fig, Path(directory)/"statystyki.png")
