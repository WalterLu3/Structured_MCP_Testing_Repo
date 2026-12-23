*! title: LCP with a symmetric pentadiagonal matrix of 100 variables (Pang and Lin)
*! source: MCPLIB, misc/panglin
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/panglin.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits and solver selections commented out.
*==>explcp.gms

$TITLE: A Sample Linear Complementarity Problem
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* *************************************************

This linear complementarity problem is one suggested by
Judice at ISMP 15, Ann Arbor.  
Originally arributed to Pang and Lin.

In this problem, f(z) = M z + q, where
M symmetric pentadiagonal, 
  M(i,i) = 6
  M(i,i-1) = -4
  M(i,i-2) = 1
and q chosen so that 
  z_i = 1, i=1,..,50
  w_i = 1, i=51,..,100

************************************************* */

sets
J	/ 1 * 100 /
alias (I,J);

positive variables
	z(J);

equations
	f(I);

f(I) ..	z(I-2) - 4*z(I-1) + 6*z(I) - 4*z(I+1) + z(I+2) 
	- 3$(ord(I) eq 1) 
	+ 1$(ord(I) eq 2) 
	+ 1$(ord(I) eq 49) 
	- 3$(ord(I) eq 50) 
	+ 4$(ord(I) eq 51) 
	+ 1$(ord(I) gt 52) =g= 0;

model panglin / f.z /;
* option mcp = path;
* panglin.optfile = 1;

option limrow = 0;
option limcol = 0;

* [testing repository: commented out, a solver limit]
* option reslim = 120;

z.l(J) = 0;
solve panglin using mcp;
