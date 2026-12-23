*! title: Two-variable NCP with two solutions and a singular Jacobian at (1, 0)
*! source: MCPLIB, christina/quarquad
*! reference: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/christina/quarquad.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  (0.1, 0.9), near the solution (0, 1)
*   run=2  (0.9, 0.1), near the solution (1, 0)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$ontext
% Two variable NCP with two solutions x=[0;1] and x=[1;0].
% The Jacobian is singular at the second solution.
$offtext

set i /1*2/;
positive variable x(i);
equation f(i);

f(i)..
  (-power(1-x('1'),4) + x('2'))$(ord(i) eq 1) + (1 - sqr(x('2')))$(ord(i) eq 2) =g= 0;   

model simple /f.x/;

* xf = [0; 1];
x.l('1') = 0.1; x.l('2') = 0.9;
x.m(i) = 0; f.l(i) = 0; f.m(i) = 0;
$if %run% == 1 solve simple using mcp;
$if %run% == 1 $exit

* xf = [1; 0];
x.l('1') = 0.9; x.l('2') = 0.1;
x.m(i) = 0; f.l(i) = 0; f.m(i) = 0;
$if %run% == 2 solve simple using mcp;









