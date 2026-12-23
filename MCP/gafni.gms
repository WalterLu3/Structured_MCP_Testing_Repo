*! title: Traffic assignment VI of Bertsekas and Gafni reduced to 5 box-constrained flows
*! source: MCPLIB, gafni
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of gafni.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The data file bert_gaf.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the tables iptx, iptz, ipty
*   run=2  starting point run2 of the tables iptx, iptz, ipty
*   run=3  starting point run3 of the tables iptx, iptz, ipty
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
*==>gafni.gms
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ******************************************************************
This problem is based on a traffic assigment problem, found in:
D.P. Bertsekas and E.M. Gafni, "Projection Methods for Variational
Inequalities with Application to the Traffic Assignment Problem",
Mathematical Programming Study 17(1982), 139-159.

Just so you know, x(i) is the flow (from node(i) to node(i++3)) on the
(longer) outside loop, and demand(I) - x(I) the flow on the (shorter)
inside loop.

The source problem here is a VI in 2*5 = 10 variables ,where the
constraints consist of non-negative bounds and x(I) + z(I) =
demand(I).  However, we can rewrite the demand constaint as z(I) =
demand(I) - x(I).  If we substitute this for the variable z(I), we get
a problem in 5 dimensions, with 5 (box) constraints on x(I).  The
substitution is similar to the one done in the reference.  The box
constraints are handled by our method, so we get a problem in 5
dimensions.

The starting points of Harker & Xiao's B-diff paper don't apply here;
all starting points will be forced to be feasible by the formulation.
****************************************************************** */


sets
run     / run1 * run7 /,
I       / 1 * 5 /,	/* nodes in the network */
types /			/* types of arcs */
	ihy,	/* inside highway */
	ion,	/* inside on-ramp */
	ioff,	/* inside off-ramp */
	iby,	/* inside bypass */
	ohy,	/* outside highway */
	oon,	/* outside on-ramp */
	ooff,	/* outside off-ramp */
	oby	/* outside bypass */
 /;

parameters
includerun (run) /
run1	01
run2	01
run3	01
	/,
demand(I),		/* flow demand, i -> i++3 */
c (I, types);		/* delay coefficients for links in the network */

scalar
gamma;
/* gamma is a coupling coefficient.  The delay on some of the 
links is increased  gamma * delay on merging links  */
* --- begin bert_gaf.dat (folded in from the MCPLIB data file)
parameters
demand (I) /
1	.1
2	.2
3	.3
4	.4
5	.5 /;

scalar	gamma / 0.5 /;

table 	c (I, types)
	ihy	ion	ioff	iby	ohy	oon	ooff	oby
1	1	1	1	1	1	1	1	1
2	1	1	1	1	1	1	1	1
3	1	1	1	1	1	1	1	1
4	1	1	1	1	1	1	1	1
5	1	1	1	1	1	1	1	1 ;

$ONTEXT
parameter demand (I) /
1	1
2	8
3	1
4	8
5	1	/;

demands are either
( .1,	.2,	.3,	.4,	.5)
or
( 1,	8	1	8	1),

with gamma set to  0, 0.5, or 4

$OFFTEXT
* --- end bert_gaf.dat
* demand and gamma data included in bertsekas and gafni files

parameter iptx(I,run);
iptx (I, "run1") = 0;
iptx (I, "run2") = demand(I) * 0.5;
iptx (I, "run3") = demand(I);

variable
	x(I)		flow on inside arcs ;
x.lo(I) = 0;
x.up(I) = demand(I);

equations
	delay(I)	[delay(outside) - delay(inside)](i to i++3) ;

delay (I) ..
* delay(outside)
(
c(I,"oon")*(1 + x(I) + power(x(I),2))
+ gamma * (1 + x(I++3) + x(I++4) + power(x(I++3)+x(I++4),2))

+ 10 * c(I,"ohy")*(1 + x(I) + x(I++3) + x(I++4)
+ power(x(I) + x(I++3) + x(I++4),2))
+ 2 * gamma * (1 + x(I++3) + power(x(I++3),2))

+ c(I++1,"oby") * (1 + x(I) + x(I++4) + power(x(I) + x(I++4),2))

+ 10 * c(I++1,"ohy") * (1 + x(I) + x(I++1) + x(I++4)
+ power(x(I) + x(I++1) + x(I++4), 2))
+ 2 * gamma * (1 + x(I++4) + power(x(I++4),2))

+ c(I++2,"oby") * (1 + x(I) + x(I++1) + power(x(I)+x(I++1),2))

+ 10 * c(I++2,"ohy") * (1 + x(I) + x(I++1) + x(I++2)
+ power(x(I) + x(I++1) + x(I++2), 2))
+ 2 * gamma * (1 + x(I) + power(x(I),2))

+ c(I++3,"ooff") * (1 + x(I) + power(x(I),2))
)

	=g=

* ignore the =g=, it should be a =n=
* delay(inside)
(
c(I,"ion")*(1 + demand(I)-x(I) + power(demand(I)-x(I),2))
+ gamma * (1 + demand(I++1)-x(I++1) + power(demand(I++1)-x(I++1),2))

+ 10 * c(I,"ihy")*(1 + demand(I)-x(I) + demand(I++1)-x(I++1)
+ power(demand(I)-x(I)+demand(I++1)-x(I++1),2))
+ 2 * gamma * (1 + demand(I++1)-x(I++1) + power(demand(I++1)-x(I++1),2))

+ c(I--1,"iby")*(1 + demand(I)-x(I) + power(demand(I)-x(I),2))

+ 10 * c(I--1,"ihy") * (1 + demand(I)-x(I) + demand(I++4)-x(I++4)
+ power(demand(I)-x(I)+demand(I++4)-x(I++4),2))
+ 2 * gamma * (1 + demand(I)-x(I) + power(demand(I)-x(I),2))

+ c(I--2,"ioff") * (1 + demand(I)-x(I) + power(demand(I)-x(I),2))
);


model gafni / delay.x /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

loop (run$sameas(run,'run%run%'),
	x.l(I) = iptx(I,run);
	solve gafni using mcp;
);
