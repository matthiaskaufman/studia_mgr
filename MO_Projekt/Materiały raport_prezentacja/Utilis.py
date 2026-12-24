import numpy as np
import matplotlib.pyplot as plot

def meshgrid(x_min,x_max,y_min,y_max,N):
    x = np.linspace(x_min,x_max,N)
    y = np.linspace(y_min,y_max,N)
    X,Y = np.meshgrid(x,y)
    return X,Y

