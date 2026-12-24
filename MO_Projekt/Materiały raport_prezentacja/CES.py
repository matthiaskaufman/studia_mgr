import numpy as np
import Definitions, Config, Utilis
import matplotlib.pyplot as plot
from matplotlib.colors import LogNorm
import math 

def Init(name):
    if name == "Rb":
        N=Config.RB_POP_PAR
        help = Definitions.rosenbrock_info()
        u0 = np.array([help[0],help[1]])
        sub = (help[1] - help[0])/2
        sigma = np.array([sub,sub]) 
        seed = np.random.randn(N,2)
        output = u0+sigma*seed 
    return output    

def generate_population(u0,covariance):
    N=Config.RB_POP_PAR
    output = np.random.multivariate_normal(u0,covariance,size = N)
    return output

def find_elite(input):
    sorted = np.argsort(input)
    end = int(len(sorted)*Config.RB_RHO_PAR)
    elite_idx = sorted[:end]
    rest_idx = sorted[end:]
    output = (elite_idx, rest_idx)
    return output

def Elite_feedback(input):
    covariance = np.cov(input,rowvar=False,ddof=0)
    mean_vector = np.mean(input,axis=0)
    output = (mean_vector,covariance)
    return output

def Stats(input):
    temp = input[0]
    values = Definitions.rosenbrock(temp[:,0],temp[:,1])
    idx = np.argsort(values) 
    best_iter = idx[0] // input[2]
    best_value = values[idx[0]]
    best_sample = temp[idx[0]]
    output = (best_iter,best_value,best_sample)
    return output

def CES_loop():
    population = Init("Rb")   
    k=0
    end = 500 
    data_vector = np.zeros((int(end*Config.RB_POP_PAR*Config.RB_RHO_PAR),2))
    while k < end:
        idx = find_elite(Definitions.rosenbrock(population[:,0],population[:,1]))
        statistics_feedback = Elite_feedback(population[idx[0],:])
        pop_len = len(population[idx[0],0])
        data_vector[pop_len*k:pop_len*(k+1)] = population[idx[0],:]
        population = generate_population(*statistics_feedback)
        k += 1
    stats_pack = (data_vector,end,pop_len)
    CES_Statistics = Stats(stats_pack)
    print(CES_Statistics)


CES_loop()

