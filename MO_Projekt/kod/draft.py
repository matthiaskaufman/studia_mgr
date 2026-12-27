  



import matplotlib.pyplot as plot
from matplotlib.colors import LogNorm


def generate_population(N):
    u0 = np.array([ND_min,ND_max])
    sigma = np.array([sigma_min,sigma_max]) 
    ND_seed = np.random.randn(N,2)
    output = u0+sigma*ND_seed
    return output


     X,Y = Utilis.meshgrid(-5,10,-5,10,500)
        plot.contourf(X,Y,Definitions.rosenbrock(X,Y),levels=np.logspace(-2,7,40),norm = LogNorm(),cmap = 'plasma',extend = 'both')
        plot.scatter(population[:, 0], population[:, 1], color='red', s=10, zorder=5)
        plot.show()

    pop_len = len(population[idx[0],0])
    data_vector[pop_len*k:pop_len*(k+1)] = population[idx[0],:]