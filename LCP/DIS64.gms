*! title: Two-variable NCP with a rank 0 Jacobian at the solution (Daryina et al. Ex. 6.4)
*! source: MCPLIB, christina/DIS64
*! reference: Example 6.4 of Daryina, Izmailov and Solodov, A Class of Active-set Newton Methods for MCPs (2004); in the Simple NCP test set of Oberlin and Wright (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf; Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/christina/DIS64.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Example 6.4 of Daryina, Izmailov and Solodov, A Class of Active-set Newton Methods for MCPs (2004); in the Simple NCP test set of Oberlin and Wright (2006), documented in MCPLIB mcplib2/christina/ss2reg_testprobs.pdf.
* Unchanged apart from this header.
$ontext
% Two variable NCP with solutions x=[0;0].
% The Jacobian is singular, with rank 0, at the solution.
$offtext

set i /1*2/;
positive variable x(i);
equation f(i);

f(i)..
  (-x('1') + x('2'))$(ord(i) eq 1) + (-x('2'))$(ord(i) eq 2) =g= 0;   

model simple /f.x/;

* xf = [0; 0];
x.l('1') = 2; x.l('2') = 4;
solve simple using mcp;









