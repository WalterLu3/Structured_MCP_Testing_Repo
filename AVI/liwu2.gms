*! title: Vertical LCP on a grid of Li and Wu, Example 2 (unsymmetric)
*! source: MCPLIB, public/liwu2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/public/liwu2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Writing a PATH option file (not used by the solve) is commented out.
* Option --m (default 120): grid size (n = m*m variables)
$if not set m $set m 120
$ontext
Vertical Complementarity Model from C. Li and S. Wu
A two-step new modulus-based matrix splitting method...
Example 2 data (unsymmetric)
Solution is x = 1_n
$offtext
option limrow = 0, limcol = 0, solprint=off;
* [testing repository: commented out, a solver selection or option file]
* $onecho > path.opt
* crash_nbcha_lim 100
* crash_perturb no
* $offecho

* $if not set m $set m 120
$if not set m $set m 120
$eval n %m%*%m%
set i / 1*%n% /;
parameter p(i), q(i), mu / 6 /, nu / 6 /;

alias(i,j);

variables x(i);
positive variables y(i);
equations eqA(i), eqB(i);

eqA(i)..
  -1.5*x(i-%m%) - 1.5*x(i-1)$mod(i.val-1,%m%) + (4+mu)*x(i) 
  - 0.5*x(i+1)$mod(i.val,%m%) - 0.5*x(i+%m%) 
  + p(i) =e= y(i);

eqB(i)..
  - 1.5*x(i-1)$mod(i.val-1,%m%) + (4+nu)*x(i) 
  - 0.5*x(i+1)$mod(i.val,%m%) 
  + q(i) =g= 0;

model lcp /eqA.x,eqB.y/;

x.l(i) = 1$mod(i.val,2);
* p(i) = x.l(i) - A*e;
p(i) = x.l(i) + 1.5$(i.val gt %m%) + 1.5$mod(i.val-1,%m%) - (4+mu) 
  + 0.5$mod(i.val,%m%) + 0.5$(i.val le %m%*(%m%-1));
* q(i) = 1 - x.l(i) - B*e;
q(i) = 1 - x.l(i) + 1.5$mod(i.val-1,%m%) - (4+nu)
   + 0.5$mod(i.val,%m%);
y.l(i) = -1.5*x.l(i-%m%) - 1.5*x.l(i-1)$mod(i.val-1,%m%) + (4+mu)*x.l(i) 
  - 0.5*x.l(i+1)$mod(i.val,%m%) - 0.5*x.l(i+%m%) + p(i);

solve lcp using mcp;
