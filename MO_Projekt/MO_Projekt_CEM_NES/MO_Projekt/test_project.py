import unittest
import numpy as np
import Config, Definitions, Utilis, CES, NES


class ProjectTests(unittest.TestCase):
    def test_definitions(self):
        for name in Config.FUNCTIONS:
            for constrained in Config.CONSTRAINT_MODES:
                problem = Definitions.problem(name, constrained)
                points = problem["minima"]
                self.assertTrue(np.allclose(problem["function"](*points.T), problem["reference"], atol=1e-8))
                self.assertTrue(np.all(Utilis.constraint_violation(problem, points) <= Config.FEAS_TOL))

    def test_projection(self):
        problem = Definitions.problem("Rb", True)
        points = np.array([[12.0, 4.0], [1.0, 1.0]])
        data = Utilis.Evaluate(problem, points, 100)
        self.assertTrue(np.allclose(data["points"], [[8.6, -2.8], [1, 1]]))
        self.assertTrue(np.all(problem["constraint"](*data["points"].T) == 0))
        problem = Definitions.problem("Camel", True)
        data = Utilis.Evaluate(problem, np.array([[3., 4.], [0.2, 0.3]]), 100)
        self.assertTrue(np.allclose(data["points"], [[0.6, 0.8], [0.2, 0.3]]))

    def test_no_rosenbrock_outside(self):
        problem = Definitions.problem("Rb", True)
        def checked(x1, x2):
            self.assertTrue(np.all(Definitions.rosenbrock_constraint(x1, x2) == 0))
            return Definitions.rosenbrock(x1, x2)
        problem["function"] = checked
        Utilis.Evaluate(problem, np.random.default_rng(42).normal(0, 10, (1000, 2)), 100)

    def test_algorithms(self):
        for name in Config.FUNCTIONS:
            for constrained in Config.CONSTRAINT_MODES:
                problem = Definitions.problem(name, constrained)
                for algorithm in (CES.CES_loop, NES.NES_loop):
                    result = algorithm(problem, Config.START_POINTS[name][0], 42)
                    summary = result["summary"]
                    history = result["history"]
                    self.assertTrue(summary["success"], str(summary))
                    self.assertEqual(summary["nfe"], len(history)*Config.POP_PAR)
                    self.assertTrue(np.all(np.diff([r["best_so_far"] for r in history]) <= 0))
                    self.assertTrue(np.all(np.isfinite([r["best_value"] for r in history])))
                    self.assertAlmostEqual(summary["objective"], problem["function"](summary["x1"], summary["x2"]))


if __name__ == "__main__":
    unittest.main()
