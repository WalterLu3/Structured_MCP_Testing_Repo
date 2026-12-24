*! title: Scalar equation sum((K - 1) x) = 0 in alpha in [0, 1], x = z/(K alpha + 1 - alpha)
*! source: MCPLIB, public/chemeq
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/public/chemeq.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
option limrow=0, limcol = 0;

set i /1*100/;
parameter K(i), z(i);
option seed = 121;
K(i) = uniform(0,1);
* z(i) = uniform(0,1);
z(i) = uniform(-1,1);

variables x(i), alpha;
equations deff, defx(i);

deff.. sum(i, K(i)*x(i) - x(i)) =n= 0;

defx(i).. x(i) =e= z(i)/(K(i)*alpha + 1 - alpha);

model chem /deff.alpha, defx.x/;
alpha.lo = 0; alpha.up = 1;
alpha.l = 0.5;
x.l(i) = z(i)/(K(i)*alpha.l + 1 - alpha.l);

solve chem using mcp;
