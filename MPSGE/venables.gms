*! title: Von Thunen - Heckscher-Ohlin Model of International Specialisation
*! source: MCPLIB, venables
*! reference: Tony Venables, working paper, October 1999 (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of venables.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Tony Venables, working paper, October 1999 (comments below).
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Run 2 draws random factor endowments (GAMS's default seed) and starts
* from run 1's solution.
* Instances, selected with --run (default 1):
*   run=1  uniform endowments
*   run=2  random endowments
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$title	von Thunen - Heckscher-Ohlin Model of International Specialisation

*	Based on Tony Venables' working paper --  October, 1999

set	g	Goods /0*2/,
	r	Regions /r1*r100/, r1(r)/r1/;

parameter	alpha(g)	Labor value shares / 0 0.62, 1 0.435, 2 0.336/
		beta(g)		Capital value shares / 0 0.38, 1 0.315, 2 0.464/
		gamma(g)	Intermediate value share / 0 0, 1 0.25, 2 0.2/
		t(g)		Transport cost coefficient / 0 0.25, 1 0.3, 2 0.2/
		tau(g)		Transport output coefficient
		e(r,*)		Factor endowments;

tau(g) = exp(t(g)/card(r));
display tau;

*	Initially solve with uniform endowments:

e(r,"labor") = 1;
e(r,"capital") = 1;

$ontext

$model:ho_vt

$sectors:
	y(g,r)		! Production coefficients
	x(g,r)		! Exports from region r into region r-1 
	m(g,r)		! Imports from region r-1 into region r

$commodities:
	p(g,r)		! Output prices
	rk(r)		! Return to capital
	w(r)		! Wage rate
	pc(g)		! Price of goods in the center

$consumers:
	ra(r)		! Representative agent
	ra_center	! Representative agent in the center

$prod:m(g,r)
	o:p(g,r)	q:1
	i:p(g,r-1)	q:tau(g)
	i:pc(g)$r1(r)	q:tau(g)

$prod:x(g,r)
	o:p(g,r-1)	q:1
	o:pc(g)$r1(r)	q:1
	i:p(g,r)	q:tau(g)

$prod:y(g,r)  s:1
	o:p(g,r)	q:1
	i:w(r)		q:alpha(g)
	i:rk(r)		q:beta(g)
	i:p("0",r)	q:gamma(g)

$demand:ra_center  s:1
	e:pc("0")	q:100
	d:pc(g)		q:1

$demand:ra(r)  s:1
	e:w(r)		q:e(r,"labor")
	e:rk(r)		q:e(r,"capital")
	d:p(g,r)	q:1

$offtext
$sysinclude mpsgeset ho_vt

$include HO_VT.GEN
solve ho_vt using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';


parameter	output(r,g)	Figure 1: Zones of specialization,
		nettrade(r,g)	Figure 2: Trade flows,
		trade(r,g)	Figure 3: Trade flows with the centre,
		realincome(r,*)	Figure 4: Factor prices and incomes,
		prices		Commodity prices relative to center;

trade(r,g) = x.l(g,r)*tau(g) - m.l(g,r);

realincome(r,"y") = ra.l(r) / prod(g, p.l(g,r)**0.333);
realincome(r,"rk") = rk.l(r) / prod(g, p.l(g,r)**0.333);
realincome(r,"w") =  w.l(r) / prod(g, p.l(g,r)**0.333);
realincome(r,"y") = realincome(r,"y") / realincome("r1","y");
realincome(r,"rk") = realincome(r,"rk") / realincome("r1","rk");
realincome(r,"w") = realincome(r,"w") /  realincome("r1","w");

output(r,g) = y.l(g,r);

nettrade(r,g) = x.l(g,r)*tau(g)-x.l(g,r+1) - m.l(g,r) + tau(g)*m.l(g,r+1);
nettrade(r,g)$r1(r) = na;

prices(r,g) = p.l(g,r) / pc.l("0");
prices(r,"0_limit") = exp(t("0")*ord(r)/card(r));
prices(r,"1_limit") = exp(-t("1")*ord(r)/card(r)) * pc.l("1")/pc.l("0");
prices(r,"2_limit") = exp(-t("2")*ord(r)/card(r)) * pc.l("2")/pc.l("0");

set rl(r) /r1 0, r20 20, r40 40, r60 60, r80 80, r100 100/;

$setglobal domain r
$setglobal labels rl

$ontext
$libinclude plot output
$libinclude plot nettrade
$libinclude plot trade
$libinclude plot realincome
$libinclude plot prices
$offtext
*	Randomize factor endowments and resolve:

e(r,"labor") = uniform(0.5,1.5);
e(r,"capital") = uniform(0.5,1.5);

$include HO_VT.GEN
solve ho_vt using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

$ontext
prices(r,g) = p.l(g,r) / pc.l("0");
prices(r,"0_limit") = exp(t("0")*ord(r)/card(r));
prices(r,"1_limit") = exp(-t("1")*ord(r)/card(r)) * pc.l("1")/pc.l("0");
prices(r,"2_limit") = exp(-t("2")*ord(r)/card(r)) * pc.l("2")/pc.l("0");

$libinclude plot prices
$offtext
