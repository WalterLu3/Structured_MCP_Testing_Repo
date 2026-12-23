*! title: Multiuser power control for digital subscriber lines (Yamashita and Luo)
*! source: MCPLIB, dsl
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of dsl.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The four solves before $exit are instances; each runs the solves before it, which give its
* target rates (from run 1's solution) and, for run 3, its starting point (run 2's solution).
* Instances, selected with --run (default 1):
*   run=1  no cooperation, no target rates
*   run=2  target rates, d >= 0
*   run=3  target rates, d free, from run 2's solution
*   run=4  target rates, d free, from (1, 1, 0)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4
* Model of competition for bandwidth in digital subscriber lines.
* The model it takens from "A Nonlinear Complementarity Approach to
* Multiuser Power Control for Digital Subscriber Lines" by Nobou
* Yamashita and Zhi-Quan Luo, which has been submitted to Optimization
* Methods and Software.

$setglobal M 2
$setglobal N 100

option seed = 1001;

set i /1 * %M%/;
set k /1 * %N%/;
alias(i,j,m);

parameter sigma(k,i)		noise power;
parameter alpha(k,i,j)		interference;
parameter p_max(i)		maximum power;
parameter delta(i)		cooperation level;
parameter target(i)		target rates;

positive variable p(k,i)	power assignment;
positive variable u(i)		multipliers;
         variable d(i)		modification to maximum;

equation fcn(k,i);
equation bnd(i);
equation tar(i);

* The derivatives in the delta term might not be correct, which is why there
* is a $exit in the model, which excludes the problems where delta(i) != 0.

fcn(k,i)..
  u(i) =g= 1.0 / (sigma(k,i) + sum(j, alpha(k,i,j)*p(k,j))) - delta(i)*sum(j$(ord(i) <> ord(j)), alpha(k,j,i)*p(k,j) / (sigma(k,j) + sum(m, alpha(k,j,m)*p(k,m))) / (sigma(k,j) + sum(m$(ord(j) <> ord(m)), alpha(k,j,m)*p(k,m))));

bnd(i)..
  p_max(i) - d(i) =g= sum(k, p(k,i));

tar(i)..
  target(i) =e= sum(k, log(1 + p(k,i) / (sigma(k,i) + sum(j$(ord(i) <> ord(j)), alpha(k,i,j)*p(k,j)))));

model dsl /fcn.p, bnd.u, tar.d/;

sigma(k,i) = uniform(0,0.1);
alpha(k,i,j)$(ord(i) <> ord(j)) = uniform(0,1);
alpha(k,i,j)$(ord(i) =  ord(j)) = 1.0;
p_max(i)   = uniform(%N% / 2, %N%);

* Start with the basic model with no cooperation and no targets.

delta(i)   = 0;
target(i)  = 0;

p.l(k,i) = 1;
u.l(i)   = 1;
d.fx(i)  = 0;

solve dsl using mcp;
$if %run% == 1 $exit

* Add a target rate to the model with no cooperation.
* The paper by Yamashita and Luo uses delta >= 0, as used in this example.

target(i) = uniform(0.80, 1.20) * sum(k, log(1 + p.l(k,i) / (sigma(k,i) + sum(j$(ord(i) <> ord(j)), alpha(k,i,j)*p.l(k,j)))));

d.lo(i)  = 0;
d.up(i)  = inf;
p.l(k,i) = 1;
u.l(i)   = 1;
d.l(i)   = 1;

solve dsl using mcp;
$if %run% == 2 $exit

* Modify the target rate modifier to be a free variable so that the rate 
* will increase or decrease (this is what the paper really suggests).
* This model has a solution, which can be found by using the starting
* point from the previous solution.

d.lo(i)  = -inf;
d.up(i)  = inf;

solve dsl using mcp;
$if %run% == 3 $exit

* This is the same problem with a different starting point in which the
* solvers fail.

p.l(k,i) = 1;
u.l(i)   = 1;
d.l(i)   = 0;

solve dsl using mcp;

$exit

* Add cooperation to the model without a target rate

delta(i) = uniform(0,1);

p.l(k,i) = 1;
u.l(i)   = 1;
d.fx(i)  = 0;

solve dsl using mcp;

* Add cooperation to the model with a target rate

target(i) = uniform(0.80, 1.20) * sum(k, log(1 + p.l(k,i) / (sigma(k,i) + sum(j$(ord(i) <> ord(j)), alpha(k,i,j)*p.l(k,j)))));

d.lo(i)  = 0;
d.up(i)  = inf;
p.l(k,i) = 1;
u.l(i)   = 1;
d.l(i)   = 1;

solve dsl using mcp;
