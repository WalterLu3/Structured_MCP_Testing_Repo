*! title: Backtrace testing model
*! source: MCPLIB, misc/btracer
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/btracer.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits and solver selections commented out.
*==>btracer.gms

$TITLE backtrace testing model
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

This model is constructed to require some backtracing,
so we can test that part of the code.

****************************************************** */

sets
J 	/ 1 * 2 /;		/* variables */
alias (I, J)

parameters
/* initial vars */
initpoint(J) /
1	1
2	3
/,
b(I) /
1	4
2	5
/;

variables
x(J);
x.lo(J) = .1;

equations
f(I);

f(I) ..		b(I) =g= 1/x(I);

model btrace	/ f.x /;

* [testing repository: commented out, a solver selection or option file]
* btrace.optfile = 1;
* option mcp = pathtest;
/* file popt /path.opt/; */
/* put popt 'vflags_leaves y'/; */
/* put popt 'vflags_solu y'/; */
/* put popt 'vflags_init y'/; */
/* put popt 'nms_mstep_frequency 1'/; */
/* put popt 'nms_ref_initial_fact 1'/; */
/* put popt 'nms_memory_size 1'/; */
/* putclose popt; */


option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

x.l(J) = initpoint(J);

solve btrace using mcp;
