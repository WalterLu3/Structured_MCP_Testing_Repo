*! title: Hock/Schittkowski #76
*! source: MCPLIB, misc/hs76
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/hs76.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Named hs076_mcp in the repository (MCPLIB: hs76): the KKT conditions of Hock and Schittkowski's
* problem 76, written out as an MCP. EMP/hs076 is the NLP, with its KKT conditions formed by EMP.
* The loop over the starting points now solves the one selected by --run.
* MCPLIB leaves out starting points run1 to run1 of the table; so does this file.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 2):
*   run=2  starting point run2 of the table iptx
*   run=3  starting point run3 of the table iptx
*   run=4  starting point run4 of the table iptx
*   run=5  starting point run5 of the table iptx
*   run=6  starting point run6 of the table iptx
$if not set run $set run 2
$ifE (%run%<2)or(%run%>6) $abort --run must be between 2 and 6

*==>hs76.gms

$TITLE Hock/Schittkowski #76
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #76 from
Hock & Schittkowski: Test Examples for NLP Codes.
Lecture Notes in Economics and Mathematical Systems 187,
Springer-Verlag, Berlin - Heidelberg - New York, 1981.


min	f(x) := x1^2 + .5*x2^2 + x3^2 + .5*x4^2
		- x1*x3 + x3*x4
		- x1 - 3*x2 + x3 - x4

s.t.	Ax - b = 0
	x >= 0

f(x) := 0.5*xQx + cx
HS reported initial point:
x = (.5, .5, .5, .5).
HS reported solution:
x = (.272727, 2.0909, -.26e-10, .545454),
obj = -4.6818181

****************************************************** */

sets
run	/ run1 * run6 /,
J 	/ 1 * 4 /,		/* variables */
I	/ 1 * 3 /;		/* constraints */
alias (J,JJ)

parameters

includerun (run) /
run1	0
run2	01
run3	01
run4	01
run5	01
run6	01 /,
/* first run is suggested HS point */
/* run 2-6 are Geiger/Kanzow start points */

c (J) /
1	-1
2	-3
3	1
4	-1 /,
b (I) /
1	-5
2	-4
3	1.5 /;

table Q(J,JJ)		/* obj function matrix */
	1	2	3	4
1	2		-1	
2		1		
3	-1		2	1
4			1	1	;

table A(I,J)		/* constraint matrix */
	1	2	3	4
1	-1	-2	-1	-1
2	-3	-1	-2	1
3		1	4		;


table iptx(J,run)	/* initial primal vars */
	run1	run2	run3	run4	run5	run6
1	0.5	0.5     0	10	0	1
2	0.5	0.5     0	10	1	2
3	0.5	0.5     0	10	0	3
4	0.5	0.5     0	10	1	4	;

table ipty(I,run)	/* initial dual vars */
	run1	run2	run3	run4	run5	run6
1		0	0	10	0	3
2		0	0	10	1	2
3		0	0	10	0	1	;

scalar
objval ;

positive variables
x(J),			/* primal variables */
u(I);			/* dual variable */

equations
dx(J),			/* derivative of Lagrangian wrt x */
du(I);			/* derivative of Lagrangian wrt u */

dx(J) ..	sum(JJ,Q(J,JJ)*x(JJ)) + c(J)
		- sum(I, u(I)*A(I,J))
		=g= 0;

du(I) ..	sum (J, A(I,J)*x(J)) =g= b(I);

model hs76	/ dx.x, du.u /;
* option mcp = path;
* [testing repository: commented out, a solver selection or option file]
* hs76.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /hs76.out/;
put out;
put "HS #76 " /;

loop (run$sameas(run,'run%run%'),
	x.l(J) = iptx(J,run);
	u.l(I) = ipty(I,run);

	solve hs76 using mcp;

	put "Run ", ord(run):2:0 /;
	put "       primals"/;
	put " --------------"/;
	loop (J,
		put (x.l(J)):15:8 /;
	);
	put "       duals"/;
	put " --------------"/;
	loop (I,
		put (u.l(I)):15:8 /;
	);

	objval = .5 * sum (J, x.l(J)*sum(JJ, Q(J,JJ)*x.l(JJ)))
		+ sum(JJ, c(JJ)*x.l(JJ));

	put " Objective value: ", objval:15:8 //;
);
