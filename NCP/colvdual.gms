*! title: Dual Of Colville Problem Number 2
*! source: MCPLIB, colvdual
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of colvdual.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Colville's problem number 2 (its dual).
* The data file colville.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the tables xinit, yinit
*   run=2  starting point run2 of the tables xinit, yinit
*   run=3  starting point run3 of the tables xinit, yinit
*   run=4  starting point run4 of the tables xinit, yinit
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4
*==> colvdual.gms
$TITLE Dual Of Colville Problem Number 2
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

$ontext
This NCP is constructed from the following NLP:

        min     -b'x + y'Qy + 2 * sum_j d[j]*y[j]**3

        s.t.    A'x <= c + 2Qy + 3*diag(d)*diag(y)*y
                y >= 0
                x >= 0

If we formulate the KKT conditions,
we get the complementarity problem below.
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
set run / run1 * run4 /;

parameter
xinit(K,run),
yinit(M,run),
includerun (run) /
run1    01
run2    01
run3    01
run4    01
	/ ;

table xinit (K,run)
	run1	run2	run3		run4
1
2
3			5.17404
4
5			3.0611087
6			11.8395454
7
8
9			.103894
10						;

table yinit (M, run)

	run1	run2	run3		run4
1			.3
2			.3334676
3			.4
4			.4283101
5			.223964			;

* start point 1
xinit(K,"run1") = 0.0001;
xinit("7","run1") = 60;
yinit(M,"run1") = 0.0001;

* start point 2
xinit(K,"run2") = B(K);
yinit(M,"run2") = 0;
yinit("5","run2") = 1;

positive variables
	x(K)	primal variables
	y(M)	more primal variables
	u(M)	dual variables ;

equations
 	delx(K)		del_x f + del_x g * u
	dely(M)		del_y f + del_y g * u
	cs(M)		constraint slacks ;

delx(K) ..	sum(M,A(K,M)*u(M)) - B(K) =G= 0.0;

dely(M) ..	2.0*sum(I,Q(M,I)*y(I)) + 6.0*SQR(y(M))*d(M) - 
		2.0*sum(I,Q(M,I)*u(I)) - 6.0*u(M)*d(M)*y(M) =G= 0.0;

cs(M) .. 	c(M) + 2.0*sum(I,Q(M,I)*y(I)) +
		3.0*d(M)*SQR(Y(M)) - sum(K,A(K,M)*x(K)) =G= 0.0;

model colvdual / delx.x, dely.y, cs.u /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 4000;
* option reslim = 120;

loop (run$sameas(run,'run%run%'),
        x.l(K) = xinit(K,run);
        y.l(M) = yinit(M,run);
	u.l(M) = yinit(M,run);
        solve colvdual using mcp;
);
