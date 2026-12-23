*! title: Sellami's NLP #0
*! source: MCPLIB, misc/sellami0
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/sellami0.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* MCPLIB leaves out starting points run1 to run1 of the table; so does this file.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 2):
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
$if not set run $set run 2
$ifE (%run%<2)or(%run%>3) $abort --run must be between 2 and 3

*==>Sellami0.gms

$TITLE Sellami's NLP #0
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #0 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x) := sin^2(x1) + cos^2(x2)

	
s.t.	Ax - b <= 0.
	
****************************************************** */

sets
run	/ run1 * run4 /,
J 	/ 1 * 2 /,
I	/ 1 * 2 /;
alias (J,JJ);


parameters

includerun (run) /
run1	0
run2	01
run3	01
run4	0 /,

b(I)	/	/* constraint rhs */
1	-1
2	2 /
;

table ipt(J,run)	/* initial points */
	run1	run2	run3	run4
1	-2	3	3.14	-5
2	2	-3	-1.57	5	;

table A(I,J)	/* constraint matrix */
	1	2
1	-1	1
2	1	1	;

scalar
objval ;

variables
	x(J),
	u(I);
u.lo(I) = 0;

equations
	dx(J),		/* del of Lagrangian wrt x */
	du(I);		/* del of Lagrangian wrt u */


dx(J) ..	  ( 2 * sin(x(J)) * cos(x(J)) )$(ord(J) = 1)
		- ( 2 * cos(x(J)) * sin(x(J)) )$(ord(J) = 2)
		+ sum(I, u(I) * A(I,J))
		=e= 0;

du(I) ..	b(I) - sum(J, A(I,J) * x(J)) =g= 0;

model sellami0	/ dx.x, du.u /;

* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* sellami0.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 600;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami0.out/;
put out;
put "Sellami #0 " /;

loop (run$sameas(run,'run%run%'),
	x.l(J) = ipt(J,run);
	u.l(I) = 0;

	solve sellami0 using mcp;

	put "Run ", ord(run):2:0 /;
	put "       x"/;
	put " --------------"/;
	loop (J,
		put (x.l(J)):15:8 /;
	);
	put "       u"/;
	put " --------------"/;
	loop (I,
		put (u.l(I)):15:8 /;
	);

	objval = power(sin(x.l("1")),2) + power(cos(x.l("2")),2);
	put " Objective value: ", objval:15:8 //;
);
