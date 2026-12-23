*! title: Backtrace / rayterm testing model
*! source: MCPLIB, misc/rayterm
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/rayterm.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Solver limits and solver selections commented out.
*==>rayterm.gms

$TITLE backtrace / rayterm testing model
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

This model is constructed to require some backtracing,
so we can test that part of the code.
It should terminate in a ray.

****************************************************** */

sets
J 	/ 1 * 4 /;		/* variables */
alias (J, I);
alias (J, K);

parameters
A(I,J,K) /
1.1.1   3
1.1.2   2
1.2.2   2
2.1.1   2
2.2.2   1
3.1.1   3
3.1.2   1
3.2.2   2
4.1.1   1
4.2.2   3
/,

b (I,J),

c (I)   /
1       -6
2       -2
3       -1
4       -3
/,
/* initial vars */
initpoint(J) /
1	.1
2	1
3	1
4	.1
/;


table b(I,J)
        1       2       3       4
1                       1       3
2       1               3       2
3                       2       3
4                       2       3       ;

positive variable
x(J);

equations
f(I);

f(I) ..         sum ((J,K), A(I,J,K)*x(J)*x(K))
                + sum (J, b(I,J)*x(J))
                + c(I) =g= 0;

model rayterm	/ f.x /;

* [testing repository: commented out, a solver selection or option file]
* rayterm.optfile = 1;
/*
file popt /pathtest.opt/;
put popt 'vflags_init y'/;
put popt 'vflags_leaves y'/;
put popt 'vflags_solu y'/;
put popt 'vflags_backtrace y'/;
put popt 'vflags_ratiotest y'/;
put popt 'nms_mstep_frequency 1'/;
put popt 'nms_ref_initial_fact 1'/;
put popt 'nms_memory_size 1'/;
putclose popt;
*/


option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

x.l(J) = initpoint(J);

solve rayterm using mcp;

