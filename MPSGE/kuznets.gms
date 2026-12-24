*! title: A Model of the Environmental Kuznets Curve
*! source: MCPLIB, kuznets
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: MCP
*! tags: fixed-vars
* Testing repository version of kuznets.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Solver limits and option files are commented out.
$title  A Model of the Environmental Kuznets Curve 

table	SAM	Base year social accounting matrix (row sum = column sum = 0)

	x	y	c
px	30		-30
py		70	-70
w	-9	-50	59
r	-20	-20	40
tax	-1		1;

scalar
		q0	Shadow value of environmental amenity /5/,

		alpha	Environmental remediation coefficient	/0.1/,
		beta	Pollution transmission rate	/2/

		sigmaq	CES elasticity - Q versus C	/0.5/
		sigmax	CES elasticity - X production	/1/,
		sigmay	CES elasticity - Y production	/1/,

		etaK	Remediation level		/0.1/,
		etaT	Pigouvian tax level
		etaT0	Base year tax level

		k	Capital stock index,
		kr0	Base year remediation level,
		tx0	Base year Pigouvian tax;

kr0 = etaK * Q0 * alpha;
display kr0;

tx0  = -sam("tax","x")/sam("px","x");
etaT = -sam("tax","x")/(beta*q0);
etaT0 = etaT;
display etat;
k = 1;

$ontext

$model:kuznets

$sectors:
	x	! X sector output (index)
	y	! Y sector output (index)

$commodities:
	px	! X sector good 
	py	! Y sector good 
	pq	! Environmental quality
	w	! Wage rate
	r	! Rental rate

$consumers:
	ra	! Representative agent

$auxiliary:
	q	! Environmental quality index
	tau	! Pigouvian tax on X (ad-valorem)
	kr	! Remediation capital

$demand:ra  s:sigmaq  c:1
	d:pq	q:q0
	d:px	q:-sam("px","c")  c:
	d:py	q:-sam("py","c")  c:
	e:w	q:(-sam("w","x")-sam("w","y"))
	e:r	q:(k*(-sam("r","x")-sam("r","y")+kr0))
	e:r	q:(-kr0)	r:kr
	e:pq	q:q0		r:q

$report:
	v:welfare	w:ra


$prod:x  s:sigmax
	o:px	q:sam("px","x")  a:ra n:tau  m:tx0
	i:w	q:(-sam("w","x"))
	i:r	q:(-sam("r","x"))

$prod:y  s:sigmay
	o:py	q:sam("py","y")
	i:w	q:(-sam("w","y"))
	i:r	q:(-sam("r","y"))

$constraint:tau
	tau * px * x =e= etaT * pq * q / etaT0;

$constraint:kr
	kr * r * kr0 =e= etaK * alpha * pq *  q0 * q;

$constraint:q
	q =e= kr**alpha/x**beta;
*.	log(q) =e= alpha * log(kr) - beta*log(x);

$offtext
$sysinclude mpsgeset kuznets

tau.up = 1/tx0-0.01;
tau.l = 1;
kr.l = 1;
q.l = 1;

* [testing repository: commented out, a check of the benchmark or a solution]
* kuznets.iterlim = 0;
* $include KUZNETS.GEN
* solve kuznets using mcp;
* kuznets.iterlim = 8000;

etaT=1;
etaK=1;

$ontext
*	Do a couple of diagonalization steps:

q.fx = kr.l**alpha/x.l**beta;
$include KUZNETS.GEN
solve kuznets using mcp;

q.fx = 0.5 * (q.l + kr.l**alpha/x.l**beta);
$include KUZNETS.GEN
solve kuznets using mcp;

q.fx = 0.5 * (q.l + kr.l**alpha/x.l**beta);
$include KUZNETS.GEN
solve kuznets using mcp;
$offtext

*	Finally try to solve the full system:

*q.lo = 0.001;
q.lo = 0.0;
q.up = inf;
$include KUZNETS.GEN
solve kuznets using mcp;

