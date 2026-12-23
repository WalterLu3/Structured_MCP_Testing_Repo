*! title: A Three-Sector Business Cycle Model Solved by Mixed Complementarity
*! source: MCPLIB, fixedpt
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of fixedpt.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: a message to Michael Ferris from the model's author, quoted at the top of the file.
* The two solves are instances; run 2 starts from run 1's solution.
* Instances, selected with --run (default 1):
*   run=1  with small positive lower bounds on prices and quantities
*   run=2  those bounds removed, from run 1's solution
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$ontext
Michael, Steve, Alex:

I may be reinventing the wheel, but it is also possible that I have come
across
a novel (and potentially very useful) application of MCP.  I would be
pleased if
any of you could provide some reactions.

Think dynamic programming.  The policy improvement algorithm.  You want
to
solve a functional relationship:

	V(K) = c(K,x) + f( V(K'(K,x) )

The usual approach is iterative -- pick an approximation for V(K'),
solve a set
of optimization problems on a grid over K, then update the approximation
of
V(K') and continue.

I can do this in one step using MCP.  Use a Taylor approximation for
V(K'),
then put together first order conditions for optimization problmes
defined
on the grid, and finally append an OLS approximation of the Taylor
series
coefficients as an additional set of first order conditions in the same
MCP.

There are many applications for this procedure in OR, but I came across
the idea
when I was looking at the macroeconomic literature on real business
cycle models.
Attached is an RBC model with three sectors -- so far as I know, this
type of model
is rarely applied because of the difficulty involved in computation. 
We  (PATH with
no preprocessor) solves it in about 6 seconds!

Any suggestions?

$offtext

$TITLE  A Three-Sector Business Cycle Model Solved by Mixed Complementarity

*------------------------------------------------------------------------
*	Parameters which characterize the approximation scheme:

set	i	Grid points on the capital stock approximation	/1*10/;

scalar	kbar	Mid-point of initial capital			/5.1/;

set	t	Number of terms in Taylor series (quadratic)	/t0*t2/;

*------------------------------------------------------------------------
*	These parameters characterize the economics:

set	s  states of the world /s1,s2/;

set	j  produced goods /g1, g2, g3/;

alias (s,ss);

scalar	rho	Intertemporal elasticity parameter	/1.2 /
	beta	Discount factor				/0.90/
	lamda	Single period survival share		/0.80/

parameter

	alpha(j)	Value share in final demand /g1 0.5, g2 0.25, g3 0.25/
	kvs(j)		Capital value share /g1 0.8, g2 0.3, g3 0.5/
	cvs(j)		Consumption value share /g1 0.5, g2 0.3, g3 0.2/
	theta(s)	State productivity multiplier /s1 1.05, s2 0.75/

	k0(i)		Initial capital stock
	e(t)		Taylor expansion exponent;

table  pi(s,ss)  Transition probability matrix (from row to column)

		s1	s2
	s1	0.8	0.2
	s2	0.4	0.6;

*	Set up constant parameters for the calculation:

e(t) = ord(t) - 1;
k0(i) = 2 * kbar * ord(i) / card(i);
display k0;

variables	u(i,s)		Utility at initial capital i in state s
		p(i,s)		Marginal utility of current output
		pk(i,s)		Price of capital
		c(i,s)		Consumption
		inv(i,s)	Investment
		k(i,s)		End of period capital
		d(i,s)		Approximation error
		uh(i,s,ss)	Following period utility  
		ug(i,s,ss)	Gradient wrt K of following utility
		gamma(t,s)	Taylor approximation parameters
		y(j,i,s)
		py(j,i,s)
		a(i,s)
		w(i,s)
		rk(i,s);

equations	udef		Defines current utility
		mkt_c		Output market
		mkt_k		Capital market
		opt_c		Optimality for consumption
		opt_k		Optimality for capital
		opt_inv		Optimality for investment
		dev		Defines approximation errors
		uhdef		Defines subsequent utility 
		ugdef		Defines marginal utility
		olsopt		Optimality conditions for OLS estimate

		prf_y		
		mkt_y
		prf_a
		mkt_l
		mkt_rk;

udef(i,s)..	u(i,s) =e= 
		( (1-beta) * c(i,s)**(1-rho) + 
		beta * sum(ss, pi(s,ss) * uh(i,s,ss)**(1-rho)) )**(1/(1-rho));

mkt_c(i,s)..	theta(s) * a(i,s) =e= c(i,s) + inv(i,s);

mkt_k(i,s)..	lamda * k0(i) + inv(i,s) =g= k(i,s);

prf_y(j,i,s)..	rk(i,s)**kvs(j) * w(i,s)**(1-kvs(j)) =g= py(j,i,s);

mkt_y(j,i,s)..	py(j,i,s)*y(j,i,s) =e= a(i,s) * p(i,s) * cvs(j);

prf_a(i,s)..	p(i,s) =g= prod(j, (py(j,i,s)/cvs(j))**cvs(j));

mkt_l(i,s)..	w(i,s) =e= sum(j, y(j,i,s) * (1-kvs(j)) * py(j,i,s));

mkt_rk(i,s)..	rk(i,s)*k0(i) =e= sum(j, y(j,i,s) * kvs(j) * py(j,i,s));

opt_c(i,s)..	p(i,s) =e= (1-beta) * (u(i,s)/c(i,s))**rho;

opt_k(i,s)..	pk(i,s) =g= beta * sum(ss, pi(s,ss) 
			* (u(i,s)/uh(i,s,ss))**rho * ug(i,s,ss));

opt_inv(i,s)..	p(i,s) =g= pk(i,s);

uhdef(i,s,ss)..	uh(i,s,ss) =e= sum(t, gamma(t,ss)*power(k(i,s)-kbar,e(t)));

ugdef(i,s,ss)..	ug(i,s,ss)=e=sum(t,e(t)*gamma(t,ss)*power(k(i,s)-kbar,e(t)-1));

dev(i,s)..	d(i,s) =e= u(i,s)-sum(t, gamma(t,s) * power(k0(i)-kbar,e(t)));

olsopt(t,s)..	sum(i, d(i,s) * power(k0(i)-kbar,e(t))) =e= 0;

model rbc /
	udef.u
	mkt_c.p
	mkt_k.pk
	opt_c.c
	opt_k.k
	opt_inv.inv
	dev.d
	uhdef.uh
	ugdef.ug
	olsopt.gamma
	prf_y.y
	mkt_y.py
	prf_a.a
	mkt_l.w
	mkt_rk.rk /;

*	Initialize variables:

u.l(i,s) = 1;
p.l(i,s) = 1;
pk.l(i,s) = 1;
c.l(i,s)  = 1;
k.l(i,s) = 1;
inv.l(i,s) = 1;
d.l(i,s) = 1;
uh.l(i,s,ss) = 1;
ug.l(i,s,ss) = 1;
gamma.l(t,s) = 1;
y.l(j,i,s) = 1;
py.l(j,i,s) = 1;
a.l(i,s) = 1;
w.l(i,s) = 1;
rk.l(i,s) = 1;


*	Install lower bounds which prevent domain violations:

u.lo(i,s) = 1.0e-5;
p.lo(i,s) = 1.0e-5;
c.lo(i,s)  = 1.0e-5;
uh.lo(i,s,ss) = 1.0e-5;
py.lo(j,i,s) =  1.0e-5;
w.lo(i,s) =  1.0e-5;
rk.lo(i,s) = 1.0e-5;

*	Install lower bounds which have economic motivation:

y.lo(j,i,s) = 0;
a.lo(i,s) = 0;
k.lo(i,s) = 0;
pk.lo(i,s) = 0;
inv.lo(i,s) = 0;

solve rbc using mcp;
$if %run% == 1 $exit

u.lo(i,s) = -inf;
p.lo(i,s) = -inf;
c.lo(i,s)  = -inf;
uh.lo(i,s,ss) = -inf;
py.lo(j,i,s) =  -inf;
w.lo(i,s) =  -inf;
rk.lo(i,s) = -inf;

solve rbc using mcp;
