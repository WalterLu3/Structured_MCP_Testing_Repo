*! title: Two-variable NCP, F = (x1 - 1, x2^2), with a rank 1 Jacobian at the solution
*! source: MCPLIB, christina/quad1
*! reference: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/christina/quad1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* Unchanged apart from this header.
$ontext
% Two variable NCP with solutions x=[1;0].
% The Jacobian is singular, with rank 1, at the solution.
$offtext

set i /1*2/;
positive variable x(i);
equation f(i);

f(i)..
  (x('1') - 1)$(ord(i) eq 1) + (sqr(x('2')))$(ord(i) eq 2) =g= 0;   

model simple /f.x/;

* xf = [1; 0];
x.l('1') = 0.9; x.l('2') = 0.1;
solve simple using mcp;









