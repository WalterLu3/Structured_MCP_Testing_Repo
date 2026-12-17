* Testing repository version of mcplib2/testSemi.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The option --m (the grid size) is renamed --dimension, the repository's name for a size.
* Option --dimension (default 50): grid size (the grid is dimension by dimension)
$if not set dimension $set dimension 50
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
option seed = 110;
x.l(i,j) = uniform(0,1);
y.l(i,j) = uniform(0,1);
lambda.l(i,j) = uniform(0,1);
solve lcp using mcp;
