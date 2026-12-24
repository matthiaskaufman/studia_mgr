import numpy as np

def rosenbrock(x1,x2):
    a = 1
    b = 100
    f_rosenbrock = (a-x1)**2 + b*(x2-x1**2)**2
    return f_rosenbrock

def rosenbrock_info():
    x1_s = -5
    x2_s = 10
    a = 1
    glob_min = np.array([a,a**2]).T
    rosenbrock = (x1_s,x2_s,glob_min)
    return rosenbrock

def rosenbrock_constraint(x1,x2):
    f_constraint = 1.5-0.5*x1-x2
    return f_constraint

def camel(x1,x2):
    f_camel = 2*x1**2-1.05*x1**4 + x1**6/6 + x1*x2 + x2**2
    return f_camel

def camel_info():
    x1_s = -5
    x2_s = 5
    glob_min = np.array[0,0].T
    camel = (x1_s,x2_s,glob_min)
    return camel

def camel_constraint(x1,x2):
    f_constraint = x1**2+x2**2
    return f_constraint

def himmelblau(x1,x2):
    f_himmelblau = (x1**2+x2-11)**2 + (x1+x2**2-7)**2
    return f_himmelblau

def himmelblau_info():
    x1_s = -5
    x2_s = 5
    glob_min1 = np.array[3,2].T
    glob_min2 = np.array[-2.805118,3.131312].T
    glob_min3 = np.array[-3.779310,-3.283186].T
    glob_min4 = np.array[3.584428,-1.848126].T
    glob_min = np.array[glob_min1,glob_min2,glob_min3,glob_min4].T
    himmelblau = (x1_s,x2_s,glob_min)
    return himmelblau

def himmelblau_constraint(x1,x2):
    f_constraint = 6-x1-x2
    return f_constraint   