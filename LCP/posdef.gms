*! title: A positive definite LCP
*! source: MCPLIB, misc/posdef
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/posdef.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits and solver selections commented out.
$TITLE A positive definite LCP
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ****************************************

   In this problem, we solve a
   positive definite LCP.

**************************************** */


sets
J / 1 * 3/;		/* variables / columns */

alias (I,J);		/* inequalities / rows */

parameters
M(I,J),			/* constraint matrix */
q(I) /			/* rhs vector */
1	1
2	-4
3	-5
/,
xinit(J) /		/* initial iterate */
1	6
2	6
3	0
/;

table M(I,J)
	1	2	3
1	2	1
2	1	2	1
3		1	2 ;

positive variables
x(J);		/* variables */

equations
f(I);		/* f(x) = Mx + q */

f(I) .. 
	sum(J,M(I,J)*x(J)) + q(I) =G= 0.0 ;

MODEL linear / f.x /;
* [testing repository: commented out, a solver selection or option file]
* linear.optfile=1;
* [testing repository: commented out, a solver limit]
* linear.iterlim=10;

* [testing repository: commented out, a solver selection or option file]
* option mcp=path;
option limrow=0, limcol=0;

file popt /path.opt/;
put popt 'vflags_leaves y'/;
put popt 'vflags_solu y'/;
put popt 'vflags_init y'/;
/* put popt 'nms_mstep_frequency 1'/; */
/* put popt 'preprocessing_method pGradient'/; */
/* put popt 'rank_deficient_method pGradient'/; */
/* put popt 'path_backtrace yes'/; */
putclose popt;

x.l(J) = xinit(J);
solve linear using mcp;
