*! title: One-variable NCP, F = -(1 - x)^4, with a singular Jacobian at the solution x = 1
*! source: MCPLIB, christina/quarn
*! reference: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/christina/quarn.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* Unchanged apart from this header.
$ontext
% Single variable NCP with singular Jacobian at solution x=1.
$offtext

positive variable x;
equation f;

f..
  -power(1-x,4) =g= 0;   

model simple /f.x/;

* xf = 1.0;
x.l = 0.9; x.m = 0;
f.l = 0; f.m = 0;
solve simple using mcp;









