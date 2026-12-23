*! title: LCP on a square grid with two five-point operators coupled by linear constraints
*! source: MCPLIB, public/dongbai
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/dongbai.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The size option m is renamed --dimension. MCPLIB mcplib2/testSemi.gms is this model from a
* random starting point; it is run=2.
* Instances, selected with --run (default 1):
*   run=1  from the default levels (0)
*   run=2  random starting point, seed 110 (MCPLIB testSemi.gms)
* Option --dimension (default 50): grid size (the grid is dimension by dimension)
$if not set run $set run 1
$if not set dimension $set dimension 50
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
set m /1*%dimension%/;
alias(i,j,m);

positive variables x(i,j), y(i,j), lambda(i,j);
equations eqx(i,j), eqy(i,j), cons(i,j);

eqx(i,j)..
  -x(i,j-1) - x(i-1,j) + 4*x(i,j) - x(i+1,j) - x(i,j+1) 
  + lambda(i,j-1) - lambda(i,j)
  - 1 =g= 0;

eqy(i,j)..
  -y(i,j-1) - y(i-1,j) + 4*y(i,j) - y(i+1,j) - y(i,j+1) 
  + lambda(i-1,j) - lambda(i,j)
  - 1 =g= 0;

cons(i,j)..
  x(i,j) - x(i,j+1) + y(i,j) - y(i+1,j) + 1 =g= 0;

model lcp /eqx.x, eqy.y, cons.lambda/;
$ifThen %run% == 2
* the starting point of MCPLIB mcplib2/testSemi.gms
option seed = 110;
x.l(i,j) = uniform(0,1);
y.l(i,j) = uniform(0,1);
lambda.l(i,j) = uniform(0,1);
$endIf
solve lcp using mcp;
