import numpy as np
import Definitions, Config, Utilis
import matplotlib.pyplot as plot
from matplotlib.colors import LogNorm
import math 
from scipy.optimize import approx_fprime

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

def Stats(population,sort,elite,k,end_sort,mode):
    if mode == 1:
        values = sort[0]
        best_value = values[0]
        idx = sort[1]
        best_sample = population[idx[0]]
        mean_elite = np.mean(elite,axis=0)
        mean_vector = np.mean(population,axis=0)
        sigma = np.std(population,axis=0)
        covariance = np.cov(elite,rowvar=False,ddof=0)
        corelation = np.corrcoef(population,rowvar = False)[0,1]
        output = (k,best_value,best_sample,mean_elite,mean_vector,sigma,covariance,corelation)
    if mode == 2:
        sorted = Utilis.Sort(end_sort[1],2,0)
        value = sorted[0]
        best_value = value[0]
        best_sample = end_sort[2][sorted[1][0]]
        best_iter = end_sort[0][sorted[1][0]]
        iter_count = len(end_sort)
        NFE_count = iter_count * Config.RB_POP_PAR
        global_min = Definitions.rosenbrock_info()[2]
        module = np.sqrt((best_sample-global_min[0])**2 + (best_sample-global_min[1])**2)
        output = (best_value,best_sample,best_iter,iter_count,NFE_count,module)
    return output

def pen_fun(x1,x2):
    g = Definitions.rosenbrock_constraint(x1,x2)
    gradient = approx_fprime([x1,x2],lambda p: Definitions.rosenbrock_constraint(*p),1e-5)
    norm = np.dot(gradient,gradient)
    t = -g/norm
    x_prim = [x1,x2] + t*gradient
    d = np.linalg.norm(x_prim - [x1,x2])
    values = Definitions.rosenbrock(*x_prim)    
    output = (values + Config.PENALTY_COF*d**2,g,d,values)

    return output

def CES_loop():
    k=0
    end = Config.CES_LOOP_ITER 
        
    population = Init("Rb")   
    Stat_Matrix_iter = np.zeros((end,14))
    
    while k < end: #warunek stopu 1 - limit iteracji   
        #values = Definitions.rosenbrock(*population.T)
        penalty_data = np.array([pen_fun(*sample) for sample in population])
        values = penalty_data[:,0]
        sorted = Utilis.Sort(values,2,0)
        idx = sorted[1]
        n = int(len(population) * Config.RB_RHO_PAR)
        elite = population[idx[:n]]
        Stats_data = Stats(population,sorted,elite,k,0,1)
        Stat_Matrix_iter[k,:] = np.hstack([
            *Stats_data[:6],
            Stats_data[7],
            penalty_data[idx[0], 1:]
        ])
        Covariance_curr = Stats_data[6]
        if k>0:
            Covariance_new =(1-Config.C_ALPHA)*Covariance_prev + Config.C_ALPHA*Covariance_curr
        else:
            Covariance_new = Covariance_curr
        population = generate_population(Stats_data[3],Covariance_new)

        curr_best_iter = np.min(Stat_Matrix_iter[:k+1, 1])
        if k >= 100: #warunek stopu 2 - stagnacja 
            best_iter_in100 = np.min(Stat_Matrix_iter[:k-100+1,1])
            if  best_iter_in100  - curr_best_iter < Config.STAG_COND:
                print("stagnacja winna")    
                break

        if k>0 and np.max(Stats_data[5]) < Config.VANISH_DIS:
            print("sigma winna")
            break
        Covariance_prev = Covariance_new
        k += 1
    Stat_Matrix_iter = Stat_Matrix_iter[:k+1, :]    
    Stats(0,0,0,0,Stat_Matrix_iter,2)                              
    print(Stat_Matrix_iter)
    print(Stat_Matrix_iter[:, 10:14])


CES_loop()
