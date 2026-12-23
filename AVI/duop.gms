*! title: Simple duopoly from Cantrera et al
*! source: MCPLIB, public/duop
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/public/duop.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Cantrera et al. (the title).
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Run 2 is the fixed-point formulation of the same equilibrium.
* Instances, selected with --run (default 1):
*   run=1  Nash equilibrium as an NCP
*   run=2  fixed-point formulation, x free
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$title simple duopoly from Cantrera et al

set i /1*2/;
alias(i,j);
scalar alpha 'price intercept' /20/,
       lambda 'linear cost coeff' /4/,
       rho 'inverse elasticity' /1/;

positive variables x(i);
equations d_x(i);

$ontext
Nash Equilibrium:

each player maximizes phi_i (x) = p(x) x_i - lambda*x_i
inverse demand p(x) = alpha - rho*sum(i, x(i))
$offtext

d_x(i)..
  lambda - alpha + rho*(x(i) + sum(j, x(j))) =g= 0;

model duop /d_x.x/;
$if %run% == 1 solve duop using mcp;
$if %run% == 1 $exit

* fixed point problem
equation fix(i);

fix(i)..
x(i) =e= (alpha - lambda)/(2*rho) - sum(j$(not sameas(i,j)), x(j))/2;

model fixpt /fix/;
* to get equations
x.lo(i) = -inf;
$if %run% == 2 solve fixpt using mcp;
