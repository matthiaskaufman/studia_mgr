import numpy as np


def rosenbrock(x1, x2):
    return (1-x1)**2 + 100*(x2-x1**2)**2


def rosenbrock_constraint(x1, x2):
    return 1.5 - 0.5*x1 - x2


def rosenbrock_line(x1):
    return 1.5 - 0.5*x1


def rosenbrock_exact(points):
    points = points.copy()
    points[:, 1] = rosenbrock_line(points[:, 0])
    return points


def camel(x1, x2):
    return 2*x1**2 - 1.05*x1**4 + x1**6/6 + x1*x2 + x2**2


def camel_constraint(x1, x2):
    return x1**2 + x2**2 - 1


def himmelblau(x1, x2):
    return (x1**2+x2-11)**2 + (x1+x2**2-7)**2


def himmelblau_constraint(x1, x2):
    return 6 - x1 - x2


def problem(name, constrained=False):
    definitions = {
        "Rb": ("Rosenbrock", rosenbrock, rosenbrock_constraint, "eq", (-5, 10),
               False, [[1, 1]], [[1, 1]], 0.0),
        "Camel": ("Three-Hump Camel", camel, camel_constraint, "ineq", (-5, 5),
                  True, [[0, 0]], [[0, 0]], 0.0),
        "Himmelblau": ("Himmelblau", himmelblau, himmelblau_constraint, "ineq", (-5, 5),
                       True, [[3, 2], [-2.805118, 3.131312], [-3.779310, -3.283186],
                              [3.584428, -1.848126]], [[3.320457500314409, 2.679542499685591]],
                       19.56975828530824)
    }
    label, function, constraint, kind, limits, bounded, minima, constrained_minima, reference = definitions[name]
    return {
        "name": name, "label": label, "function": function,
        "constraint": constraint, "kind": kind, "limits": limits,
        "bounded": bounded, "constrained": constrained,
        "minima": np.array(constrained_minima if constrained else minima, dtype=float),
        "reference": reference if constrained else 0.0,
        "exact": rosenbrock_exact if name == "Rb" and constrained else None,
        "curve": rosenbrock_line if name == "Rb" and constrained else None
    }
