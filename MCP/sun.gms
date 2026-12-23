*! title: Box-constrained problem with quadratic neighbour terms and a triangular matrix
*! source: MCPLIB, sun
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of sun.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The fixed size $setglobal n 400 is now the option --dimension.
* Option --dimension (default 400): number of variables
$if not set dimension $set dimension 400
set i /1*%dimension%/;

alias (i,j);

parameter M(i,j);
M(i,i) = 1;
M(i,j)$(ord(j) gt ord(i)) = 2;

parameter q(i);
q(i) = -1;

positive variable x(i);
x.up(i) = 1;

equation f(i);

f(i)..
  sqr(x(i-1)) + sqr(x(i)) + x(i-1)*x(i) + x(i)*x(i+1) 
  + sum(j, M(i,j)*x(j)) + q(i) =e= 0;

model sun /f.x/;

x.l(i) = 0.5;
solve sun using mcp;


