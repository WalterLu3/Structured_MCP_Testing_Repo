*! title: Nonlinear MCP on a 4000-point tridiagonal system with a quadratic bound on y
*! source: MCPLIB, poz2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of poz2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  y = 0
*   run=2  y = -0.5
*   run=3  y = -1
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
set i /1*4000/;

alias (i,j);

parameter A(i,j);
A(i,i) = 2;
A(i,i+1) = -1;
A(i+1,i) = -1;

parameter b(i);
b(i) = 1;

positive variable f(i);
variable y(i);

equation deff(i), defy2(i);

deff(i)..
  f(i) =e= sum(j, A(i,j)*y(j)) + b(i);

defy2(i)..
  y(i) =g= -1.5*f(i) + 0.25*sqr(f(i));

model poz2 /defy2.f,deff.y/;

y.l(i) = 0;
f.l(i) = sum(j, A(i,j)*y.l(j)) + b(i);
$if %run% == 1 solve poz2 using mcp;
$if %run% == 1 $exit

y.l(i) = -0.5;
f.l(i) = sum(j, A(i,j)*y.l(j)) + b(i);
$if %run% == 2 solve poz2 using mcp;
$if %run% == 2 $exit

y.l(i) = -1.0;
f.l(i) = sum(j, A(i,j)*y.l(j)) + b(i);
$if %run% == 3 solve poz2 using mcp;

