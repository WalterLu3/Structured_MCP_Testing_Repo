* Testing repository version of mcplib2/public/smallcycle.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The comments note that this LCP has no solution.
$ontext
Small example of Lemke method cycling from CPS, page 337.
Unfortunately, it has no solution.
$offtext

set i /1*3/;
parameter q(i) /
	  2 -2
	  3 -3
	  /;

alias(i,j);

parameter M(i,j) /
	  1.1 -1
	  1.2 -1
	  1.3 1
	  2.1 1
	  2.2 1
	  3.1 1
	  3.2 1
	  3.3 1
	  /;

variables z(j);
equations deff(j);

deff(i)..
  sum(j, M(i,j)*z(j)) + q(i) =g= 0;

model simple /deff.z/;
solve simple using mcp;

$ontext
$offtext

