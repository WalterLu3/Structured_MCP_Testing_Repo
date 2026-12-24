*! title: General equilibrium with complete or incomplete asset markets, 3 traders, 10 states
*! source: MCPLIB, gei
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of gei.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Run 1 has complete markets; run 2 (icm = 1, assets unbounded) has incomplete
* markets and starts from run 1's solution.
* Instances, selected with --run (default 1):
*   run=1  complete markets
*   run=2  incomplete markets (icm = 1)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
scalar	icm	incomplete markets /0/;

set	s	states	/s0*s10/
	j	assets	/j1*j5/
	h	traders	/h1*h3/
	i	goods	/g1*g10/
	s0(s)	initial state /s0/
	s1(s)	second-period states;

s1(s) = yes$(not s0(s));


parameters	u0(h)		utility index
		c0(i,h)		reference consumption
		pi(h,s)		probability indices
		a(i,j,s)	asset payoffs
		e(i,h,s)	endowments;

scalar		r0	baseline interest /0.05/;


a(i,j,s) = uniform(0.8,1.2);
e(i,h,s) = 1/(card(i)*card(h));
c0(i,h) = 1/card(h);
u0(h) = sum(i, c0(i,h));
pi(h,s) = 1/card(s1);

$ontext

$model:gei

$sectors:
	c(h,s)		! consumption level
	cc(h)		! period 0 consumption
	w(h)		! welfare

$commodities:
	pw(h)		! welfare price index
	p(i,s)		! commodity prices by state
	pc(h,s)		! consumption price index by state
	pc0(h,s)$s1(s)	! period 0 consumption prices by terminal state

$consumers:
	ra(h)		! representative agent

$auxiliary:
	tau(h,s)$(s1(s) and icm)	! shadow price on consumption
	x(j,h)$icm			! asset holdings
	mu(j)$icm

$prod:c(h,s)  s:1
	o:pc(h,s)	q:u0(h)	   a:ra(h)  n:tau(h,s)$(s1(s) and icm)
	i:p(i,s)	q:c0(i,h)

$prod:cc(h)
	o:pc0(h,s1)	q:u0(h)
	i:pc(h,s0)	q:u0(h)

$prod:w(h)  s:1  s1.tl:0.5
	o:pw(h)		q:u0(h)
	i:pc0(h,s1)	q:u0(h)	  p:pi(h,s1)		s1.tl:
	i:pc(h,s1)	q:u0(h)	  p:(pi(h,s1)/(1+r0))	s1.tl:

$demand:ra(h)
	e:p(i,s)	q:e(i,h,s)
	d:pw(h)		q:u0(h)

$constraint:tau(h,s)$(s1(s) and icm)
	sum(i, p(i,s) * e(i,h,s)) + 
	sum((i,j), a(i,j,s) * x(j,h) * p(i,s)) =e= pc(h,s)*c(h,s)*u0(h);

$constraint:x(j,h)$icm
	sum(s1, tau(h,s1) * sum(i, p(i,s1) * a(i,j,s1))) + mu(j) =e= 0;

$constraint:mu(j)$icm
	sum(h, x(j,h)) =e= 1;

$offtext
$sysinclude mpsgeset gei

pw.l(h) = 1;
p.l(i,s0) = 1;
p.l(i,s1) = 1/card(s1);
pc.l(h,s0) = 1;
pc.l(h,s1) = 1/card(s1);
pc0.l(h,s1) = 1/card(s1);

e(i,h,s) = uniform(0,2);

$include GEI.GEN
solve gei using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';


mu.lo(j) = -inf;
x.lo(j,h) = -inf;
tau.lo(h,s) = -1;

icm = 1;
$include GEI.GEN
solve gei using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';
