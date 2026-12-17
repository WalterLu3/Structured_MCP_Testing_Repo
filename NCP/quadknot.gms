* Testing repository version of mcplib2/christina/quadknot.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the Simple NCP test set of Oberlin and Wright, An Accelerated Newton Method for Equations with Semismooth Jacobians and NCPs (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* Unchanged apart from this header.
$ontext
% Two variable NCP with solutions x=[0;1+\real_+].
% The Jacobian is singular, with rank 1, at the solution.
$offtext

set i /1*2/;
positive variable x(i);
equation f(i);

f(i)..
  (x('2') - 1)$(ord(i) eq 1) + (sqr(x('1')))$(ord(i) eq 2) =g= 0;   

model simple /f.x/;

* xf = [0; 1];
x.l('1') = 0.5; x.l('2') = 0.5;
solve simple using mcp;









