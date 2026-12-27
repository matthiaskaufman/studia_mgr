x = linspace(-10,20,31);
y = linspace(-10,20,31);
[x1,x2] = meshgrid(x,y);

f= 1.5-0.5*x1-x2;
surf(x1,x2,f)