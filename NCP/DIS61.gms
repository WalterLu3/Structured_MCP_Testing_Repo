*! title: Two-variable NCP with two solutions, Jacobian rank 0 at one (Daryina et al. Ex. 6.1)
*! source: MCPLIB, christina/DIS61
*! reference: Example 6.1 of Daryina, Izmailov and Solodov, A Class of Active-set Newton Methods for MCPs (2004); in the Simple NCP test set of Oberlin and Wright (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/christina/DIS61.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Example 6.1 of Daryina, Izmailov and Solodov, A Class of Active-set Newton Methods for MCPs (2004); in the Simple NCP test set of Oberlin and Wright (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  (1.5, -0.5), near the solution (1, 0)
*   run=2  (0.2, 0.85), near the solution (0, (sqrt(5)-1)/2)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$ontext
% Two variable NCP with solutions x=[1;0], and x=[0, 0.5*(-1+sqrt(5))]. 
% The Jacobian is singular, with rank 0, at the 1st solution.
$offtext

set i /1*2/;
positive variable x(i);
equation f(i);

f(i)..
  (sqr(x('1')-1))$(ord(i) eq 1) + (x('1') + x('2') + sqr(x('2'))- 1)$(ord(i) eq 2) =g= 0;   

model simple /f.x/;

* xf = [1; 0];
x.l('1') = 1.5; x.l('2') = -0.5;
x.m(i) = 0; f.l(i) = 0; f.m(i) = 0;
$if %run% == 1 solve simple using mcp;
$if %run% == 1 $exit

* xf = [0; (-1 + sqrt(5))/2];
x.l('1') = 0.2; x.l('2') = 0.85;
x.m(i) = 0; f.l(i) = 0; f.m(i) = 0;
$if %run% == 2 solve simple using mcp;









