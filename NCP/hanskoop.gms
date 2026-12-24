*! title: Hansen/Koopmans invariant capital stock problem
*! source: MCPLIB, hanskoop
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of hanskoop.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The loop over the starting points now solves the one selected by --run.
* Each starting point is solved twice, as in MCPLIB: first with small lower bounds on
* x(CJ), avoiding 0**(-0.3), then from that solution without them; the second is the instance.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the tables xipt, yipt, uipt
*   run=2  starting point run2 of the tables xipt, yipt, uipt
*   run=3  starting point run3 of the tables xipt, yipt, uipt
*   run=4  starting point run4 of the tables xipt, yipt, uipt
*   run=5  starting point run5 of the tables xipt, yipt, uipt
$if not set run $set run 1
$ifE (%run%<1)or(%run%>5) $abort --run must be between 1 and 5
*==>hanskoop.gms
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */
$TITLE Hansen/Koopmans invariant capital stock problem

/* ***********************************************************
Reference:
Journal of Economic Theory Vol. 5 (1972)  487-523

An invariant capital stock problem given by Hansen and Koopmans

The alpha parameter suggested was 0.7, 0.8, and 0.9 in the reference.

*********************************************************** */


sets
run	/ run1 * run5 /,	/* run1 and run2 are Pang/Gabriel ip's */
I	/ 1 * 2 /,		/* set of capital goods */
J	/ 1 * 10 /,		/* set of production processes */
CJ(J)	/ 1 * 6 /,
/*	production processes producing consumption goods */
R	/ 1 * 2 /;		/* set of resource types */

scalars
p / 0.20 /,
alpha / 0.7 /
utility ;

option utility:6;

parameters
A(I,J),
B(I,J),
C(R,J),
w(R) 	/
1	0.8
2	0.8
	 /,
includerun (run) /
run1	01
run2	01
run3	01
run4	01
run5	01
	/ ;

table A(I,J)
	1   2	3   4	5   6	7   8	9   10
1	2   2	2   2	2   2	2   2	2   2
2	3   3	2   2	1   1	1   .5	1   .5	;

table B(I,J)
	1   2	3   4	5   6	7   8	9   10
1	1.5 1.5	1.5 1.5	1.5 1.5	4   3	1.5 1.5	
2	2.7 2.7	1.8 1.8	.9  .9	.9  .4	2   1.5	;

table C(R,J)
	1   2	3   4	5   6	7   8	9   10
1	1   1	1   1	1   1	1   1	1   1
2	.5 1.5	1.5 .5	.5 1.5	1.5 .5	.5 1.5	;

table xipt(J, run)
	run1	run2	run3	run4	run5
1	.3	.5	        .3      1
2	.3	.5	.3              2
3	.3	.5	.3      .3      3
4	.3	.5	                4
5	.3	.5	        .3      5
6	.3	.5	.1              6
7	.3	.5	.3      .3      7
8	.3	.5	                8
9	.3	.5	        .3      9
10	.3	.5	.3             	10	;

table yipt(I,run)
	run1	run2	run3	run4
1				
2					;

table uipt(R,run)
	run1	run2	run3	run4
1				
2					;

positive variables
	x(J)	activity levels for production processes
	y(I)	dual variables to capital input\output constraints
	u(R)	dual variables to resource constraints ;

* v(x) = (x1 + 2.5x2)^p * (2.5x3 + x4)^p * (2x5 + 3x6)^p
equations
	del(J)		derivative of Lagrangian
	capio(I)	capital input\output constraints
	resource(R)	resource constraints ;
* f(x,u,y) = / -delv(x)	\     / 0   A-alphaB'  C'  \ / x \
*	     |    0     |  +  | B-A    0       0   |*| y |
*            \    w     /     \ -C     0       0   / \ u /

del(J) ..	- (p*(x("1") + 2.5*x("2"))**(p-1) *
		(2.5*x("3") + x("4"))**p *
		(2*x("5") + 3*x("6"))**p) $(ord(J) eq 1)

		- (p*2.5*(x("1") + 2.5*x("2"))**(p-1) *
		(2.5*x("3") + x("4"))**p *
		(2*x("5") + 3*x("6"))**p) $(ord(J) eq 2)

		- ((x("1") + 2.5*x("2"))**p *
		p*2.5*(2.5*x("3") + x("4"))**(p-1) *
		(2*x("5") + 3*x("6"))**p) $(ord(J) eq 3)

		- ((x("1") + 2.5*x("2"))**p *
		p*(2.5*x("3") + x("4"))**(p-1) *
		(2*x("5") + 3*x("6"))**p) $(ord(J) eq 4)

		- ((x("1") + 2.5*x("2"))**p *
		(2.5*x("3") + x("4"))**p *
		p*2*(2*x("5") + 3*x("6"))**(p-1)) $(ord(J) eq 5)

		- ((x("1") + 2.5*x("2"))**p *
		(2.5*x("3") + x("4"))**p *
		p*3*(2*x("5") + 3*x("6"))**(p-1)) $(ord(J) eq 6)

		+ sum(I, y(I)*(A(I,J)-alpha*B(I,J)))
		+ sum(R, u(R)*C(R,J)) 	=g= 0;

capio(I) ..	sum(J, (B(I,J)-A(I,J))*x(J)) =g= 0;

resource(R) ..	w(R) - sum(J, C(R,J)*x(J)) =g= 0;

MODEL hanskoop / del.x, capio.y, resource.u /;
option real1 = 0;

option limrow=0;
option limcol=0;
* [testing repository: commented out, a solver limit]
* option iterlim=2000;
* option reslim=120;
* option domlim = 100;

loop (run$sameas(run,'run%run%'),
	x.l(J) = xipt(J,run);
	y.l(I) = yipt(I,run);
	u.l(R) = uipt(R,run);

/*	x.l(J) = x.l(J) + 0.1$(mod(ord(j),2) eq 0) -
0.1$(mod(ord(j),2) ne 0); */

/* uncomment the next 3 lines to eliminate boundary problem
   (undefined real power, 0**-.3) */
x.lo(CJ) = 2.0e-05;
solve hanskoop using mcp;
x.lo(CJ) = 0;
	solve hanskoop using mcp;

	utility = (x.l("1") + 2.5*x.l("2"))**p *
	(2.5*x.l("3") + x.l("4"))**p *
	(2*x.l("5") + 3*x.l("6"))**p;

	display "utility v(x) = ", utility;
);

