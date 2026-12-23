*! title: Bertsekas problem as a 15-variable NCP
*! source: MCPLIB, bertsekas
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of bertsekas.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The data file bert_gaf.dat is folded in.
* The loop over the starting points now solves the one selected by --run.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  starting point run1 of the tables iptx, iptz, ipty
*   run=2  starting point run2 of the tables iptx, iptz, ipty
*   run=3  starting point run3 of the tables iptx, iptz, ipty
*   run=4  starting point run4 of the tables iptx, iptz, ipty
*   run=5  starting point run5 of the tables iptx, iptz, ipty
*   run=6  starting point run6 of the tables iptx, iptz, ipty
$if not set run $set run 1
$ifE (%run%<1)or(%run%>6) $abort --run must be between 1 and 6
*==>bertsekas.gms
$offsymxref offsymlist offuellist offuelxref
$TITLE Bertsekas problem as a 15-variable NCP
$inlinecom /* */

/* ******************************************************************
This problem is based on a traffic assigment problem, found in:
D.P. Bertsekas and E.M. Gafni, "Projection Methods for Variational
Inequalities with Application to the Traffic Assignment Problem",
Mathematical Programming Study 17(1982), 139-159.

Just so you know, x(i) is the flow (from node(i) to node(i++3)) on the
(longer) outside loop, z(i) the flow on the inside loop, and y the
dual variables.

The source problem here is a VI, where the constraints consist of
non-negative bounds and x(I) + z(I) = demand(I).  Without much
fiddling, we can write the problem as a MCP.

We can write the problem in (at least) 2 different ways.  In the
first, y is free, and the demand constraints are satisfied exactly.
In the second, we change the demand constraint to an inequality, where
extra flow is allowed.  This doesn't occur in solutions, and we can
write the problem as an NCP.

****************************************************************** */

sets
run     / run1 * run6 /,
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
run4	01
run5	01
run6	01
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

parameters
ipty(I,run),
iptx(I,run),
iptz(I,run);

table iptx(I,run)
	run1	run2	run3	run4	run5	run6
1	0	.5	100
2	0	.5	100
3	0	.5	100
4	0	.5	100
5	0	.5	100		;
table iptz(I,run)
	run1	run2	run3	run4	run5	run6
1	0	.5	100
2	0	.5	100
3	0	.5	100
4	0	.5	100
5	0	.5	100			;

ipty (I,"run1") = 0;
ipty (I,"run2") = 0.5;
ipty (I,"run3") = 100;
ipty (I,"run4") = 0;
ipty (I,"run5") = 100;
ipty (I,"run6") = 1;

positive variable
	x(I)	outside flow,
	z(I)	inside flow,
	y(I)	dual vars;

equations
	delay_o(I),
	delay_i(I),
	dem_cons(I);

delay_o(I) ..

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

	=g= y(I);


delay_i(I) ..

c(I,"ion")*(1 + z(I) + power(z(I),2))
+ gamma * (1 + z(I++1) + power(z(I++1),2))

+ 10 * c(I,"ihy")*(1 + z(I) + z(I++1) + power(z(I) + z(I++1),2))
+ 2 * gamma * (1 + z(I++1) + power(z(I++1),2))

+ c(I--1,"iby")*(1 + z(I) + power(z(I),2))

+ 10 * c(I--1,"ihy") * (1 + z(I) + z(I++4) + power(z(I)+z(I++4), 2))
+ 2 * gamma * (1 + z(I) + power(z(I),2))

+ c(I--2,"ioff") * (1 + z(I) + power(z(I),2))

	=g= y(I);


dem_cons (I) ..	x(I) + z(I) =g= demand(I);


MODEL bertsekas / delay_o.x, delay_i.z, dem_cons.y /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 1000;
* option reslim = 120;

loop (run$sameas(run,'run%run%'),
	x.l(I) = iptx(I,run);
	z.l(I) = iptz(I,run);
	y.l(I) = ipty(I,run);
	solve bertsekas using mcp;
);
