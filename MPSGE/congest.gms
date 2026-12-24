*! title: MPSGE Model with a Simple Externality in Consumption
*! source: MCPLIB, congest
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: MCP
*! tags: fixed-vars
* Testing repository version of congest.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$title	MPSGE Model with a Simple Externality in Consumption

$ontext
 
I am trying to cast a congestion externality model from a thesis into
the MPSGE formulation. In the thesis the utility function is
(simplified by me):
 
U(x1,x2,x3,Z) = a1*ln(x1) + (a2/Z)*ln(x2) + a3*ln(x3)
 
x1, x2, x3 commodities, Z is the congestion externality, produced
somewhere in the model.  a1,a2,a3: weights, sum up to 1

$offtext

*	For simplicity, I have implemented a somewhat more 
*	general spillover:

*	U(x1,x2,x3,z1,z2,z3) = (a1/z1)*ln(x1) + (a2/z2)*ln(x2) + (a3/z3)*ln(x3)

set	i /1*3/;

alias (i,j);

parameter	a(i)		Budget shares (original values),
		phi(i,j)	External effects matrix;	

a(i) = uniform(0,1);
a(i) = a(i) / sum(j, a(j));
phi(i,j) = uniform(0,0.1);

$ontext

$model:congest

$sectors:
	w
	y(i)

$commodities:
	pw	! Expenditure function
	p(i)	! Goods price
	rk(i)	! Return to sector-specific capital
	pl	! Wage rate

$consumers:
	ra	! Representative agent income level

$auxiliary:
	z(i)	! External effect on utility function
	theta(i)! Adjusted budget shares
	t(i)	! Implicit tax rate

*	Utility function with an endogenous tax which accounts for 
*	the external effect:

$prod:w  s:1
	o:pw	q:1
	i:p(i)	q:a(i)  a:ra  n:t(i)

*	Production with labor and sector-specific capital:

$prod:y(i)  s:1
	o:p(i)	q:1
	i:rk(i)	q:0.5
	i:pl	q:0.5

*	Representative agent endowed with labor and sector-specific capital
*	stocks:

$demand:ra
	e:pl	q:(card(i)/2)
	e:rk(i)	q:(uniform(0,1))
	d:pw

*	Production externalities are defined by the transmission matrix
*	phi:

$constraint:z(i)
	z(i) =e= 1 + sum(j, y(j) * phi(i,j));

*	Budget shares after adjusting for the external effects:

$constraint:theta(i)
	theta(i) * sum(j, a(j)/z(j)) =e= a(i)/z(i);

*	Implicit tax required to move the budget share to the target level:

$constraint:t(i)
	t(i) * p(i) * y(i) =e= (a(i) - theta(i)) * ra;

$offtext
$sysinclude mpsgeset congest

z.l(i) = 1;
theta.l(i) = 1;
t.lo(i) = -inf;
t.l(i) = 0;

$include CONGEST.GEN
solve congest using mcp;

scalar	taxrevenue;
taxrevenue = sum(i, t.l(i) * p.l(i) * y.l(i));
display taxrevenue;
