*! title: Sellami's NLP #1
*! source: MCPLIB, misc/sellami1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/sellami1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3

*==>Sellami1.gms

$TITLE Sellami's NLP #1
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #1 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x) := sin(x1*x1) + cos(x2*x2)

	
s.t.	Ax - b <= 0.
	
Hicham's reported solution:
x = (2.171, -1.772).

****************************************************** */

sets
run	/ run1 * run6 /,
J 	/ 1 * 2 /,
I	/ 1 * 2 /;
alias (J,JJ);


parameters

includerun (run) /
run1	01
run2	01
run3	01
run4	0
run5	0
run6	0 /,

b(I)	/	/* constraint rhs */
1	-1
2	2 /
;

table ipt(J,run)	/* initial points */
	run1	run2	run3	run4	run5	run6
1	-1	3	-20	12	2.17
2	-2	4	-10	-12	-1.77	;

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


dx(J) ..	  (cos(power(x(J),2)) * 2 * x(J) )$(ord(J) = 1)
		- (sin(power(x(J),2)) * 2 * x(J) )$(ord(J) = 2)
		+ sum(I, u(I) * A(I,J))
		=e= 0;

du(I) ..	b(I) - sum(J, A(I,J) * x(J)) =g= 0;

model sellami1	/ dx.x, du.u /;

* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* sellami1.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /sellami1.out/;
put out;
put "Sellami #1 " /;

loop (run$sameas(run,'run%run%'),
	x.l(J) = ipt(J,run);
	u.l(I) = 1;

	solve sellami1 using mcp;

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

	objval = sin( power(x.l("1"),2) ) + cos( power(x.l("2"),2) );
	put " Objective value: ", objval:15:8 //;
);
