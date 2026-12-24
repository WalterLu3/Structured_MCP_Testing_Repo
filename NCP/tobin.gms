*! title: Tobin's Spatial Price Equilibrium Model
*! source: MCPLIB, tobin
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of tobin.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The data file tobin.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the table of starting points
*   run=2  starting point run2 of the table of starting points
*   run=3  starting point run3 of the table of starting points
*   run=4  starting point run4 of the table of starting points
$if not set run $set run 1
$ifE (%run%<1)or(%run%>4) $abort --run must be between 1 and 4

*==>tobin.gms

$TITLE Tobin's Spatial Price Equilibrium Model
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ***************************************************************
Reference: R.L. Tobin, "A Variable Dimension Solution Approach for
the General Spatial Price Equilibrium Problem", Math Programming 40
(1988) 33 - 51. (see p47).

In this reference, a problem 5 nodes with 16 uni-directional arcs is
considered.  There are two commodities involved.  There is a flow and
a cost function associated with each (arc, commod) pair, and there is
a price and a flow constraint associated with each (node, commod)
pair, which gives us (5 + 16) * 2 = 42 variables and equations.  At
each node, we require that supply + flow in >= demand + flow out, that
price >= 0, and that these are complementary, for each commodity.
Similarly, on each arc and for each commodity, we require that the
price at the head (from) node + the marginal unit cost of transportation
>= the price at the tail (to) node, that the flow is non-negative, and
that at least one of these quanitities is zero.
*************************************************************** */


sets
run	/ run1 * run4 /,
* run4 is a near-optimal point
nodes	/ 1 * 5 /,
arcs	/ 1 * 16 /,
comod	/ 1 * 2 /;
alias	(nodes, nnodes);
alias	(comod, ccomod);


parameter includerun (run) /
run1	01
run2	01
run3	01
run4	01
	/;

parameters
A(nodes,arcs)		node-arc incidence matrix of network
gamma(arcs, comod)	component of arc cost
omega(arcs,comod)	component of arc cost
delta(arcs,comod,comod) component of supply function
*	could get by with one less dimension in delta, but
*	that would not generalize to > 2 commodities
b(nodes,comod)		component of supply function
jx(nodes,comod)		component of supply function
e(nodes,comod)		component of demand function
g(nodes,comod)		component of demand function
u(nodes, nodes,comod)	component of supply function
initflow(arcs, comod, run)	initial values
initprice(nodes, comod, run)	initial prices ;
* --- begin tobin.dat (folded in from the MCPLIB data file)
* data lines for the tobin problem

table A(nodes,arcs)	Node-arc indicence matrix of network
	1   2	3   4	5   6	7   8	9   10
1	1   1	1   -1		-1
2	-1	    1	1   1	    -1
3	    -1		-1	1   1	1   1
4		-1			-1
5			    -1		    -1

  +	11  12	13  14	15  16
1	-1	
2		    -1
3	    -1		-1
4	1   1	1	    -1
5		-1  1	1   1    ;

table gamma(arcs, comod)	component of arc cost
	1	2
1	1	2
2	2	4
3	3	2
4	1	1
5	2	2
6	3	4
7	1	2
8	2	2
9	3	1
10	1	1
11	2	4
12	3	4
13	1	4
14	2	1
15	3	6
16	1 	1 ;

table omega(arcs, comod)	component of arc cost
	1		2
1	2.0e-4		1.0e-4
2	1.98e-5		3.96e-5
3	3.0e-4		1.0e-4
4	1.6e-3		4.8e-3
5	2.0e-4		3.0e-4
6	5.94e-5		3.96e-5
7	4.0e-4		2.0e-4
8	1.6e-3		1.6e-3
9	2.0e-4		2.0e-4
10	1.98e-5		7.92e-5
11	1.0e-4		4.0e-4
12	3.96e-5		3.96e-5
13	3.2e-3		1.6e-3
14	1.6e-3		3.2e-3
15	3.0e-4		1.0e-4
16	6.4e-3		6.4e-3 ;

table delta(arcs, comod, comod)	component of supply function
	1.2	2.1
1	.1	.1
2	.2	.2
3	.3	.4
4	.2	.5
5	.1	.6
6	.4	.3
7	.5	.2
8	1.0	0.1
9	.2	.1
10	.4	.2
11	.1	.7
12	.2	.2
13	.3	.1
14	.4	1.0
15	.2	.3
16	.1	.2 ;

table b(nodes,comod)		component of supply function
	1	2
1	15	20
2	20	10
3	15	10
4	40	40
5	30	10 ;

table jx(nodes,comod)		component of supply function
	1	2
1	.02	.03
2	.04	.06
3	.04	.06
4	.02	.03
5	.01	.02 ;

table e(nodes,comod)		component of demand function
	1	2
1	40	30
2	60	80
3	20	60
4	60	50
5	40	80 ;

table g(nodes,comod)		component of demand function
	1	2
1	.02	.03
2	.04	.06
3	.04	.06
4	.02	.03
5	.01	.02

table u(nodes, nodes, comod)	component of supply function
	1.1	2.1	3.1	4.1	5.1
1		.02	.01	.01
2	.05		.02		.02
3	.04	.02		.02	.04
4	.03		.02		.02
5		.01	.01	.04	

  +	1.2	2.2	3.2	4.2	5.2
1		.04	.02	.02
2	.1		.04		.04
3	.08	.04		.04	.08
4	.06		.04		.04
5		.02	.02	.08	    ;
* --- end tobin.dat
table initflow(arcs, comod, run) initial values
	1.run1	2.run1	1.run2	2.run2	1.run3	2.run3	1.run4  2.run4
1			1	1	1	1.1		12.4
2			1	1	1.1	1.2
3			1	1	1.2	1.3
4			1	1	1.3	1.4
5			1	1	1.4	1.5
6			1	1	1.5	1.6		10.7
7			1	1	1.6	1.7	8.9
8			1	1	1.7	1.8	5.9
9			1	1	1.8	1.9	3.5
10			1	1	1.9	1		15.9
11			1	1	1	1.1
12			1	1	1.1	1.2		3.8
13			1	1	1.2	1.3		7.86
14			1	1	1.3	1.4
15			1	1	1.4	1.5
16			1	1	1.5	1.6			;

table initprice(nodes, comod, run) initial prices
	1.run1	2.run1	1.run2	2.run2	1.run3	2.run3	1.run4	2.run4
1			1	1	1.6	1.7	19.1	18
2			1	1	1.7	1.8	19.5	22.4
3			1	1	1.8	1.9 	15.6	20.8
4			1	1	1.9	1	18.6	16.8
5			1	1	1	1.1	19.6	27	;

	
positive variables
	flow (arcs, comod),	/* flow of commodity j on arc i */
	price (nodes, comod);	/* cost of commodity j at node i */

equations
	mprofit (arcs, comod),	/* marginal profit of selling commodity j */
				/* from node head(arc) at node tail(arc) */
	flowcons (nodes, comod); /* conservation of flow constraints */


mprofit (arcs, comod) ..
	gamma(arcs, comod) + omega(arcs,comod)*power(flow(arcs,comod),4)
	+ sum (ccomod$(ord(ccomod) ne ord(comod)),
		 delta(arcs, comod, ccomod)*flow(arcs, ccomod)
		)
	+ sum(nodes, A(nodes,arcs)*price(nodes, comod))
	=g= 0;

flowcons (nodes, comod) ..
	b(nodes,comod) + jx(nodes,comod)*power(price(nodes,comod), 2)
	- (e(nodes,comod) - g(nodes,comod)*power(price(nodes,comod), 2))
	+ 2*sum(nnodes$(ord(nnodes) ne ord(nodes)),
		 u(nodes,nnodes,comod)*price(nodes,comod)
		)
	- sum(arcs, A(nodes,arcs)*flow(arcs, comod))
	=g= 0;

MODEL tobin / mprofit.flow, flowcons.price /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 10000;
* option reslim = 500;

loop (run$sameas(run,'run%run%'),
	flow.l(arcs, comod) = initflow(arcs, comod, run);
	price.l(nodes, comod) = initprice(nodes, comod ,run);
/*
display flow.l;
flow.l (arcs, comod)$((sum(nodes,
A(nodes,arcs)*price.l(nodes,comod))) gt 0) = 0;	
flow.l (arcs, comod)$((sum(nodes,
A(nodes,arcs)*price.l(nodes,comod))) lt 0) =
max(flow.l(arcs,comod), 1); 
display flow.l;
*/
	solve tobin using mcp;

);
