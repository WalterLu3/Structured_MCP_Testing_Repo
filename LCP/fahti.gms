*! title: LCP with M = U'U for an upper triangular U of ones and twos (Fahti)
*! source: MCPLIB, misc/fahti
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/fahti.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits and solver selections commented out.
*==>explcp.gms

$TITLE: A Sample Linear Complementarity Problem
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* *************************************************

This linear complementarity problem is one suggested by
Judice at ISMP 15, Ann Arbor.  
Originally arributed to Fahti.

In this problem, f(z) = U^T U z + q, where
U = 1  2  2  .... 2
    0  1  2  .... 2
       .      .   .
          .   .   .
               1  2
		  1
and q  = -e

************************************************* */

sets
J	/ 1 * 16 /
alias (I,J);

parameter
q(I);

q(I) = -1;

positive variables
	z(J);

equations
	f(I);

f(I) ..	sum(J, 4*(min(ord(J),ord(I)) - 1) * z(J)) + 
	sum(J$(ord(J) gt ord(I)), 2 * z(J)) + 
	sum(J$(ord(J) eq ord(I)), z(J)) + 
	sum(J$(ord(J) lt ord(I)), 2 * z(J)) + q(I) =g= 0;

model fahti / f.z /;
* option mcp = path;
* fahti.optfile = 1;

option limrow = 0;
option limcol = 0;

* [testing repository: commented out, a solver limit]
* option reslim = 120;

z.l(J) = 0;
solve fahti using mcp;
