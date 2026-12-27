import numpy as np
import matplotlib.pyplot as plot

def meshgrid(x_min,x_max,y_min,y_max,N):
    x = np.linspace(x_min,x_max,N)
    y = np.linspace(y_min,y_max,N)
    X,Y = np.meshgrid(x,y)
    return X,Y

def Sort(input,mode,N):
    idx = np.argsort(input)
    if mode == 1:
        output = (input[idx[0]],idx[0])
    if mode == 2:
        output = (input[idx],idx)
    if mode == 3:
        output = (input[idx[N]],idx[N])
    return output

