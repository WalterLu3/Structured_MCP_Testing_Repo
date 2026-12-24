*! title: Growth model with entry of new firms and a blueprint cost, 1990 to 2010
*! source: MCPLIB, romer
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of romer.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Run 1 fixes the variety adjustments; run 2 sets them from run 1's solution.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  fixed adjustments
*   run=2  adjustments from run 1
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$ontext
Here is a strange one.  The attached model solves, barely, as it
currently stands.  If you add a few statements at the end, including
a third solve, the first solve fails.  (Remove the $ontext/$offtext
at the bottom of the file.)  Attached are both the file (romer.gms)
and the options file for path.
$offtext

set	t		time periods /1990*2010/,
	tfirst(t)	initial period
	tlast(t)	terminal period;

tfirst(t) = yes$(ord(t) eq 1);
tlast(t) = yes$(ord(t) eq card(t));

scalar	eta	blueprint cost					/ 1 /
	uref	reference utility level
	rho	discount rate					/ 0.95 /
	theta	inverse elasticity - intertemporal substitution / 2 /
	f0	initial number of firms
	alpha	value share and elasticity (magic parameter)	/ 0.4 /
	
parameter
	pref(t)	reference price
	qref(t)	reference quantity;

f0 = 0.1;
qref(t) = 1.02**(ord(t)-1);
pref(t) = 0.95**(ord(t)-1);
uref = sum(t, pref(t) * qref(t));

$ontext

$model:romer

$sectors:
	u	! Intertemporal utility
	y(t)	! Macro production
	x(t)	! Aggregate intermediate
	i(t)	! Investment (new firms)
	n(t)	! Number of firms

$consumers:
	ra	! Representative agent
	entr(t)	! Entrepreneur
	
$commodities:
	pu	! Utility price 
	py(t)	! Macro output price
	pl(t)	! Wage rate
	px(t)	! Variety-adjusted price of X
	pf(t)	! Firm value
	pm(t)	! Markup value
	pft	! Price of terminal firms

$auxiliary:
	qadjust(t)	! Quantity adjustment
	padjust(t)	! Price adjustment
	tfirm		! Terminal firm price

*	Intertemporal optimization determines the time path of
*	consumption (and investment):

$prod:u   s:(1/theta)
	o:pu		q:uref
	i:py(t)		q:qref(t)	p:pref(t)

*	Macro production combines labor and intermediates to
*	produce output:

$prod:y(t)   s:1
	o:py(t)		q:1
	i:pl(t)		q:1	p:(1-alpha)
	i:px(t)		q:1	p:alpha		

*	Each unit of intermediate is produced at a marginal cost of
*	unity.  The output price is adjusted to account for variety
*	effects:

$prod:x(t)
	o:px(t)		q:1	a:ra		n:padjust(t)
	i:py(t)		q:1	a:entr(t)	t:(1/alpha-1)

*	Investment in period t produces a blueprint and a new
*	firm in period t+1:

$prod:i(t)
	o:pf(t+1)	q:1
	i:py(t)		q:eta

*	Every firm at the start of period t earns a share of markup 
*	revenue and results in a firm in the following period:

$prod:n(t)
	o:pf(t+1)	q:1
	o:pft$tlast(t)	q:1
	o:pm(t)		q:1
	i:pf(t)		q:1

*	The representative agent sells labor services in each 
*	period, owns all firms in period 1 and purchases all 
*	firms in the post-terminal period.  Quantity adjustments
*	in the px(t) market account for the number varieties being
*	produced, but these have no budget effect because of 
*	associated price adjustments on the x sector output:

$demand:ra
	e:pl(t)		q:1
	e:pf(tfirst)	q:f0
	e:pft		q:(-1)		r:tfirm
	e:px(t)		q:1		r:qadjust(t)
	d:pu		q:uref

$demand:entr(t)
	d:pm(t)		q:1

$constraint:tfirm
	sum(t$tlast(t+1), n(t+1) - n(t) * (1 + 0.01)) =g= 0;

$constraint:qadjust(t)
	qadjust(t) =e= (n(t)**(1/alpha-1) - 1) * x(t);

$constraint:padjust(t)
	x(t) * padjust(t) =e= qadjust(t);


$offtext
$sysinclude mpsgeset romer

* Was 6000
* [testing repository: commented out, a solver limit]
* romer.iterlim = 10000;

qadjust.lo(t) = -inf;
padjust.lo(t) = -inf;

qadjust.fx(t) = 0;
padjust.fx(t) = 0.1;

$include ROMER.GEN
solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

qadjust.fx(t) = (n.l(t)**(1/alpha-1) - 1) * x.l(t);
padjust.fx(t) = qadjust.l(t)/x.l(t) ;

display qadjust.l, padjust.l;

$include ROMER.GEN
solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';


*-->remove the ontext/offtext here!!!

$ontext

qadjust.lo(t) = -inf;
padjust.lo(t) = -0.9;
qadjust.up(t) = +inf;
padjust.up(t) = +inf;

$include ROMER.GEN
solve romer using mcp;
$offtext

$ontext
path.opt
pro_new_nbchange_limit 100;

$offtext
