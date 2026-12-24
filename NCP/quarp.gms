*! title: One-variable NCP, F = (1 - x)^4, with solutions 0 and 1
*! source: MCPLIB, christina/quarp
*! reference: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/christina/quarp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* Instances, selected with --run (default 1):
*   run=1  0.1, near the solution 0
*   run=2  0.9, near the solution 1
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$ontext
% Single variable NCP with singular Jacobian at solution x=1.
$offtext

positive variable x;
equation f;

f..
  power(1-x,4) =g= 0;   

model simple /f.x/;

* xf = 0.0;
x.l= 0.1; x.m = 0;
f.l = 0; f.m = 0;
$if %run% == 1 solve simple using mcp;
$if %run% == 1 $exit

* xf = 1.0;
x.l = 0.9; x.m = 0;
f.l = 0; f.m = 0;
$if %run% == 2 solve simple using mcp;









