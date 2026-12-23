*! title: Colville Problem Number 2
*! source: MCPLIB, colvnlp
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of colvnlp.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Colville's problem number 2.
* The data file colville.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the tables xinit, yinit
*   run=2  starting point run2 of the tables xinit, yinit
*   run=3  starting point run3 of the tables xinit, yinit
*   run=4  starting point run4 of the tables xinit, yinit
*   run=5  starting point run5 of the tables xinit, yinit
*   run=6  starting point run6 of the tables xinit, yinit
$if not set run $set run 1
$ifE (%run%<1)or(%run%>6) $abort --run must be between 1 and 6
*==> colvnlp.gms
$TITLE Colville Problem Number 2
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

$ontext
This NCP is constructed from the following NLP:

	min	-c'y + y'Qy + sum_j d[j]*y[j]**3

	s.t.	A'y >= b
		y >= 0

If we formulate the KKT conditions, we get the complementarity problem
below.
$offtext
* --- begin colville.dat (folded in from the MCPLIB data file)

sets
K	/ 1 * 10 /,	/* cons */
M	/ 1 * 5 / ;	/* vars */
alias(M,I);

$OFFLISTING

parameters
b(K) /
1 -40
2 -2
3 -0.25
4 -4
5 -4
6 -1
7 -40
8 -60
9 5
10 1 /,
d(M) /
1 4
2 8
3 10
4 6
5 2 /,
c(M) /
1 -15
2 -27
3 -36
4 -18
5 -12 /,
Q(I,M),
A(K,M);

table   Q(I,M)
	1	2	3	4	5
1	30	-20	-10	32	-10
2	-20	39	-6	-31	32
3	-10	-6	10	-6	-10
4	32	-31	-6	39	-20
5	-10	32	-10	-20	30      ;

table   A(K,M)
	1	2	3	4	5
1	-16	2		1	0
2              -2		0.4	2
3	-3.5		2
4		-2		-4	-1
5		-9	-2	1	-2.8
6	2		-4
7	-1	-1	-1	-1	-1
8	-1	-2	-3	-2	-1
9	1	2	3	4	5
10	1	1	1	1	1       ;

$ONLISTING
* --- end colville.dat
set run	/ run1 * run6 /;

parameters
xinit(K,run),
yinit(M,run),
includerun (run) /
run1	01
run2	01
run3	01
run4	01
run5	01
run6	01
	/ ;

table xinit (K,run)
	run1	run2	run3		run4	run5	run6

1				
2							
3			5.17404				7.1095325
4
5			3.0611087			6.07997629
6			11.8395454			16.08565651
7
8
9			.103894
10									;

table yinit (M, run)

	run1	run2	run3		run4	run5	run6
1			.3				.3
2			.3334676			.34304936
3			.4				.4
4			.4283101			.60368375
5			.223964				.25579981	;

	
* start point 1
xinit(K,"run1") = 0.0001;
xinit("7","run1") = 60;
yinit(M,"run1") = 0.0001;

* start point 2
xinit(K,"run2") = B(K);
yinit(M,"run2") = 0;
yinit("5","run2") = 1;

* approx solution point; start point 3

* start point 4
xinit(K,"run4") = 1.0001;
yinit(M,"run4") = 1.001;

* start point 5
xinit(K,"run5") = 1.000;
yinit(M,"run5") = 1.000;


positive variables
	y(M)	primal variables
	x(K)	dual variables ;

equations
 	dely(M)	derivative of Lagrangian wrt y
	cs(K)	constraints ;

dely(M).. 
	c(M) + 2*sum(I,Q(I,M)*y(I)) +
	3*d(M)*sqr(y(M)) - sum(K, A(K,M)*x(K)) =G= 0 ;

cs(K) ..
	sum(M, A(K,M)*y(M)) - b(K) =G= 0 ;


model colville	/ dely.y, cs.x /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

loop (run$sameas(run,'run%run%'),
	x.l(K) = xinit(K,run);
	y.l(M) = yinit(M,run);
	solve colville using mcp;
);
