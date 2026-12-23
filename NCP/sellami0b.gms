*! title: Sellami's NLP #1 - alternative form
*! source: MCPLIB, misc/sellami0b
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of mcplib2/misc/sellami0b.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Solver limits and solver selections commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
*   run=4  starting point run4 of the table of starting points
*   run=5  starting point run5 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5

*==>foo.gms

$TITLE Sellami's NLP #1 - alternative form
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************

Problem #1 from H. Sellami's Ph.D. thesis, section 6.1.4

Sellami gives the following problem:

min	f(x) := sin(x1*x1) + 2 * cos(x2*x2)

	
s.t.	Ax - b <= 0.
	
Hicham's reported solution:
x = (2.171, -1.772), y = (2.9432, 1.6017).

We have expressed x1 and x2 in terms of the nonnegative
variables y1 and y2, yielding an NCP in these 2 vars.

****************************************************** */

sets
run	/ run1 * run6 /,
J 	/ 1 * 2 /,
I	/ 1 * 2 /;

parameters

includerun (run) /
run1	01
run2	01
run3	01
run4	01
run5	01
run6	0 /,

b(I)	/	/* constraint rhs */
1	-1
2	2 /
;

table ipt(J,run)	/* adjusted to account for reform */
	run1	run2	run3	run4	run5	run6
1	0	0	23	0	0	2.943
2	5	0	2	0	32	1.601	;

table A(I,J)	/* constraint matrix */
	1	2
1	-1	1
2	1	1	;

scalars
x1,		/* x1 := 0.5 * (3 + y1 - y2 */
x2,		/* x2 := 0.5 * (1 - y1 - y2 */
oval,		/* calculated from y1, y2 */
objval ;	/* calculated from x1, x2 */

positive variables
y1, y2;

equations
dy1, dy2;

dy1 ..	  cos(0.25*power(3+y1-y2,2)) * 0.5 * (3 + y1 - y2)
	+ 2 * sin(0.25*power(1-y1-y2,2)) * 0.5 * (1 - y1 - y2)
	=g= 0;

dy2 ..	- cos(0.25*power(3+y1-y2,2)) * 0.5 * (3 + y1 - y2)
	+ 2 * sin(0.25*power(1-y1-y2,2)) * 0.5 * (1 - y1 - y2)
	=g= 0;

model foo	/ dy1.y1, dy2.y2 /;

* [testing repository: commented out, a solver selection or option file]
* option mcp = path;
* foo.optfile = 1;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 60;

* [testing repository: commented out, a solver limit]
* option domlim = 100;

file out /foo.out/;
put out;
put "Sellami #1 - alt " /;

loop (run$sameas(run,'run%run%'),
	y1.l = ipt("1",run);
	y2.l = ipt("2",run);

	solve foo using mcp;

	x1 = 0.5 * (3 + y1.l - y2.l);
	x2 = 0.5 * (1 - y1.l - y2.l);

	put "Run ", ord(run):2:0 /;
	put "       x              y"/;
	put "   ------------   ------------"/;
	put x1:15:8, y1.l:15:8 /;
	put x2:15:8, y2.l:15:8 //;

	objval = sin(x1*x1) + 2 * cos(x2*x2);
	oval = sin(0.25*power(3+y1.l-y2.l,2)) + 2 * cos(0.25*power(1-y1.l-y2.l,2));

	put " Objective value: ", objval:15:8 /;
	put " Objective (alt): ", oval:15:8 //;
);
