*! title: Four-variable NCP of Jiang and Qi with a continuum of solutions
*! source: MCPLIB, jiangqi
*! reference: Jiang and Qi, SIAM J. Control Optim. 35 (1997) 178-193 (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of jiangqi.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Jiang and Qi, SIAM J. Control Optim. 35 (1997) 178-193 (comments below).
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  (0.1, 0.01, 0.01, 0.01)
*   run=2  (1, 1, 1, 1)
*   run=3  (2, 2, 2, 2)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
$ontext
Problem due to Jiang and Qi, SICON 35 (1997) pp 178-193.

Solution is (a,0,0,0) for any a in [0,3]
$offtext

set i /1*4/;

alias (i,j);

positive variables x(i);

equation f(i);

f(i)..
  (-x('2') + x('3') + x('4'))$(ord(i) eq 1)
+ (x('1') - (4.5*x('3')+2.7*x('4'))/(x('2')+1))$(ord(i) eq 2)
+ (5 - x('1') - (0.5*x('3')+0.3*x('4'))/(x('3')+1))$(ord(i) eq 3)
+ (3 - x('1'))$(ord(i) eq 4)
=g= 0;

model jiang /f.x/;

x.l('1') = 0.1;
x.l('2') = 0.01;
x.l('3') = 0.01;
x.l('4') = 0.01;
$if %run% == 1 solve jiang using mcp;
$if %run% == 1 $exit

x.l(i) = 1;
$if %run% == 2 solve jiang using mcp;
$if %run% == 2 $exit

x.l(i) = 2;
$if %run% == 3 solve jiang using mcp;

