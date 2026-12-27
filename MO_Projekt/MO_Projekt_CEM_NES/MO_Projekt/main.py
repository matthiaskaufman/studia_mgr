from pathlib import Path
import Config, Definitions, Utilis, CES, NES


def run_problems():
    results = []
    algorithms = ((CES.CES_loop, Config.CES_VARIANTS), (NES.NES_loop, Config.NES_VARIANTS))
    for name in Config.FUNCTIONS:
        for constrained in Config.CONSTRAINT_MODES:
            problem = Definitions.problem(name, constrained)
            for algorithm, variants in algorithms:
                for start in Config.START_POINTS[name]:
                    for seed in Config.SEEDS:
                        result = algorithm(problem, start, seed)
                        result["summary"]["variant"] = "base"
                        results.append(result)
                if Config.PARAMETER_STUDY:
                    study = variants + Config.PENALTY_VARIANTS if constrained else variants
                    for params in study:
                        result = algorithm(problem, Config.START_POINTS[name][0], Config.SEEDS[0], **params)
                        result["summary"]["variant"] = ", ".join(f"{key}={value:g}" for key, value in params.items())
                        results.append(result)
            print(f"{problem['label']} | ograniczenia: {constrained} | gotowe", flush=True)
    return results


def visualize(results, directory):
    for name in Config.FUNCTIONS:
        for constrained in Config.CONSTRAINT_MODES:
            problem = Definitions.problem(name, constrained)
            group = [r for r in results if r["summary"]["function"] == name and r["summary"]["constrained"] == constrained]
            folder = directory/f"{name}_{'ograniczenia' if constrained else 'bez_ograniczen'}"
            for algorithm in ("CEM", "NES"):
                selected = [r for r in group if r["summary"]["algorithm"] == algorithm]
                base = [r for r in selected if r["summary"]["variant"] == "base" and r["summary"]["seed"] == Config.SEEDS[0]]
                target = folder/algorithm
                Utilis.plot_convergence(base, target/"starty")
                variants = [r for r in selected if r["summary"]["variant"] != "base"]
                if variants:
                    Utilis.plot_convergence([base[0], *variants], target/"parametry")
                for i, result in enumerate(base):
                    path = target/f"start_{i+1}"
                    Utilis.plot_path(problem, result, path)
                    Utilis.plot_population(problem, result, path)
                    Utilis.plot_stats(problem, result, path)
            comparison = [r for r in group if r["summary"]["variant"] == "base" and r["summary"]["seed"] == Config.SEEDS[0]]
            Utilis.plot_convergence(comparison, folder/"porownanie")


def main():
    directory = Path(Config.OUTPUT_DIR)
    results = run_problems()
    if Config.SAVE_CSV:
        Utilis.export_csv(results, directory)
    if Config.SAVE_PLOTS or Config.SHOW_PLOTS:
        visualize(results, directory)
    return results


if __name__ == "__main__":
    main()
