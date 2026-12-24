*! title: Regional trading arrangement and endogenous growth
*! source: MCPLIB, endog
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: MCP
*! tags: fixed-vars
* Testing repository version of endog.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Options are declared through Rutherford's CGI web interface (cgi.gms) in MCPLIB; each 'cgi
* input' line is replaced by what cgi.gms does outside the web interface, $if not setglobal
* name $setglobal name default, and its output and plot calls are commented out.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Run 1 applies the trade reform; the following runs relax the growth limit step by step
* (a while loop in MCPLIB), and the last run solves the primal formulation.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  trade reform
*   run=2  growth limit relaxed, step 1
*   run=3  growth limit relaxed, step 2
*   run=4  growth limit relaxed, step 3
*   run=5  growth limit relaxed, step 4
*   run=6  growth limit relaxed, step 5
*   run=7  growth limit relaxed, step 6
*   run=8  growth limit relaxed, step 7
*   run=9  growth limit relaxed, step 8
*   run=10  growth limit relaxed, step 9
*   run=11  growth limit relaxed, step 10
*   run=12  growth limit relaxed, step 11
*   run=13  growth limit relaxed, step 12
*   run=14  growth limit relaxed, step 13
*   run=15  growth limit relaxed, step 14
*   run=16  growth limit relaxed, step 15
*   run=17  growth limit relaxed, step 16
*   run=18  growth limit relaxed, step 17
*   run=19  growth limit relaxed, step 18
*   run=20  growth limit relaxed, step 19
*   run=21  growth limit relaxed, step 20
*   run=22  growth limit relaxed, step 21
*   run=23  final solve (primal)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>23) $abort --run must be between 1 and 23
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$setglobal fta mercosur
$setglobal replace y	
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $setglobal cgicase merc_ty	

$title  Regional trading arrangement and endogenous growth

*       Policy parameters:

* Product variety effects
$if not setglobal variety $setglobal variety yes
* Remove imperfect competition
$if not setglobal crts $setglobal crts no

* Trade reform arrangement
$if not setglobal fta $setglobal fta gft
* Export price improvement (percentage)
$if not setglobal access $setglobal access 2

* Baseline equilibrium interest rate
$if not setglobal r $setglobal r 0.05
* Baseline equilibrium growth rate
$if not setglobal g $setglobal g 0.02
* Baseline import tariff
$if not setglobal tm0 $setglobal tm0 0.11
* Tariff rate following reform
$if not setglobal tariff $setglobal tariff 0
* Replacement tax instrument
$if not setglobal replace $setglobal replace c

* Benchmark intermediate value share
$if not setglobal alpha $setglobal alpha 0.66
* Import share of intermediate demand
$if not setglobal thetai $setglobal thetai 0.23
* Elasticity of transformation -- domestic v. export
$if not setglobal etadx $setglobal etadx 2
* Elasticity of domestic blueprints wrt return
$if not setglobal etab_d $setglobal etab_d 2
* Elasticity of Mercosur varieties wrt return
$if not setglobal etab_merc $setglobal etab_merc 2
* Elasticity of NAFTA varieties wrt return
$if not setglobal etab_nafta $setglobal etab_nafta 4
* Elasticity of ROW varieties wrt return
$if not setglobal etab_row $setglobal etab_row 4
* Year of tariff reform implementation
$if not setglobal reform_yr $setglobal reform_yr 1997

*----------------------------------------------------------------------

set     cols(*) SAM columns /y, import, invest, fd, colsum, mn/
        rows  SAM rows    /pd, pm, px, ps, pfx, pl, rk, rb, mk, t, rowsum/;

set     tax_instr /c, k, y, cm /;
set     replace(tax_instr)  Replacement tax instrument /%replace%/;

set     f		 firm types / 
			d		Domestic, 
			nafta		North American Firms (US - Mexico - Canada)
			mercosur	Mercosur Firms (Brazil - Argentina - Peru)
			row		Rest of World /
	import(f)	imported firms /nafta, mercosur, row/
	rr(f)		/nafta, mercosur, row /;

cols(f) = yes;

*----------------------------------------------------------------------
*       Input parameters are listed here:

set     t               time periods /1997*2050/,
        tm_reform(t)    time period of reform /%reform_yr%*2050/;

scalar  
	primal	Flag for primal termination		/ 0 /
	dual	Flag for dual termination criterion	/ 1 /
        r       Baseline equilibrium interest rate	/ %r% /
	access	Export price improvement		/ %access% /
        g       Baseline equilibrium growth rate	/ %g% /
        etadx   Elasticity of transformation (d vs x)   / %etadx% /
        etaxx   Elasticity of transformation (d vs x)   /  3      /
        alpha   Intermediate value share                / %alpha% /
        thetai  Import share of intermediate demand     / %thetai% /
	crts	Switch for CRTS submodel		

        tm0     Baseline import tariff                 / %tm0% /
        kgrow   upper bound on firm growth              / 0.05 /
        theta   inverse intertemporal elasticity        / 2    /
        lamda   Capital survival share                  / 0.93/;

crts = 1$(%crts%);

parameter
        kvs(*)  Capital value share in X                /d 0.5,  m 0.25/
        mvs(*)  Import value share in X                 /d   0,  m 0.75/
        fcshr(*) Fixed cost share of markup revenue     /d 0.1,  m 0.9/,
        mvsi(*) Import value share of investment        /d 0.5,  m 0.75/
	etab(*)	Elasticity of supply for blueprints	/d		%etab_d%,   
							 nafta		%etab_nafta%,   
							 mercosur	%etab_merc%,   
							 row		%etab_row% /,
	firms	Number of unexploited firms /nafta 1.5, mercosur 1.1,  row 2.0/
	mnshare	Multinational ownership share /d 0, nafta 1, mercosur 1,  row 1/;
	
firms(import) = 0;

parameter
	impshr(f)  base year import shares / mercosur 0.16, nafta 0.28, row 0.56/
	expshr(f)  base year export shares / mercosur 0.11, nafta 0.13, row 0.76/;

*	For now assume that all importing firms have a common
*	set of characteristics

kvs(import) = kvs("m");
mvs(import) = mvs("m");
fcshr(import) = fcshr("m");
mvsi(import) = mvsi("m");

*----------------------------------------------------------------------

parameter
        mktshr  base year market share,
        x0(f)   user cost of intermediates by firm (gross markup)
        l0(f)   labor demand associated with firm f, 
        e0(f)   exported production associated with firm f, 
        d0(f)   domestic production associated with firm f,
        mk0(f)  base year markup revenue,
        vk0(f)  value of capital inputs
        mx0(f)  imported inputs to intermediate by firm, 
        m0(f)   Aggregate base year imports (net of tariff),
        dx0(f)  domestic inputs to intermediate by firm
	pwx(f)	world export ;

set     tl(t)           decades /2000,2010,2020,2030,2040,2050/
        tfirst(t)       initial period
        tlast(t)        terminal period
        klim(*,t)       investment limits;

alias (f,ff), (t,tt);
tfirst(t) = yes$(ord(t) eq 1);
tlast(t) = yes$(ord(t) eq card(t));

parameter
        pref(t)		reference price,
        qref(t)		reference quantity,
        year(t)		numeric value of year,
        f0(f)		base year value of firm equity, 
        fc0(f)		recuring fixed cost of operation,
        i0(f)		Base year new firm creation, 
        id0(f)		firm creation demand for domestic inputs, 
        im0(f)		firm creation demand for imported inputs,
	ir0(f)		firm creation rents
        ix0(f)		base year investment in X-sector capital,
        kx0(f)		base year physical capital stock in X
        tm(f,t)		time path of tariffs,
        mkchk		cross check of markup revenue (should be all zero)
        sam(*,*)        Base year social accounting matrix;

scalar  c0      base year final consumption (domestic plust imports),
        rk0     net rate of return to capital (bae year user cost)
        uref    reference utility level
        trev    Base year tariff revenue
        invst   Base year investment;

pwx(rr) = 1;
year(t) = 1996 + ord(t);

*       Only apply investment limits in the first 10 years:

klim(import,t) = no;
klim(import,t)$(year(t) le 2010) = yes;

*------------------- Benchmarking algebra is here ----------------------

mktshr(f)$import(f) = thetai * impshr(f);
mktshr("d") = 1-thetai;

x0(f) = mktshr(f) * alpha;
l0(f) = mktshr(f) * (1-alpha);
mk0(f) =    x0(f) * (1-alpha);
vk0(f) = kvs(f) * (x0(f) - mk0(f));
mx0(f) = mvs(f) * (x0(f) - mk0(f));
dx0(f) = (1-kvs(f)-mvs(f)) * (x0(f) - mk0(f));

rk0 = 1/(1-r) - lamda;
kx0(f) = vk0(f) / rk0;
display r, lamda, rk0;

mkchk(f) = mk0(f) - (dx0(f)+mx0(f)+rk0*kx0(f))*(1/alpha-1);
abort$smax(f, round(mkchk(f),5)) "Markup revenue does not match!",mkchk;

fc0(f) = fcshr(f) * mk0(f);
f0(f)  = (1 - fcshr(f)) * mk0(f) / r;

i0(f)  = g * f0(f);
id0(f)$(etab(f) lt +inf) = (1-mvsi(f)) * i0(f) * (1-r) * etab(f) / (1 + etab(f));
im0(f)$(etab(f) lt +inf) =    mvsi(f)  * i0(f) * (1-r) * etab(f) / (1 + etab(f));
ir0(f)$(etab(f) lt +inf) =               i0(f) * (1-r) *   1     / (1 + etab(f));

id0(f)$(etab(f) eq +inf) = (1-mvsi(f)) * i0(f) * (1-r);
im0(f)$(etab(f) eq +inf) =    mvsi(f)  * i0(f) * (1-r);
ir0(f)$(etab(f) eq +inf) = 0;

display g, f0, id0, im0;

ix0(f)  = kx0(f) * (g + 1 - lamda);
display ix0;

invst = sum(f, (1-r)*i0(f)+ix0(f)+fc0(f)-mk0(f)-vk0(f));
trev = tm0 * sum(f,mx0(f)+im0(f))/(1+tm0);

*       Calibrate final consumption:

c0 = 1 - alpha - invst + trev + sum(f, (1-mnshare(f))*ir0(f));
display c0, alpha, invst, trev;

*       Domestic output:

d0(f) = mktshr(f) * (c0 + sum(ff, dx0(ff) + fc0(ff) + id0(ff) + ix0(ff)));

*       Calibrate export levels to assure base year capital account balance:

e0(f) = mktshr(f) * ( sum(ff, mx0(ff) + im0(ff)) / (1+tm0) +  sum(ff, mnshare(ff)*ir0(ff)) );

m0(f)   = (mx0(f)+im0(f)) / (1+tm0);

tm(f,t) = tm0;

*       Generate a report of base year social accounts:

sam("pd","y")  =  sum(f, d0(f));
sam("pfx","y") =  sum(f, e0(f));
sam("px","y")  = -sum(f, x0(f));
sam("pl","y")  = -sum(f, l0(f));

sam("px",f) = x0(f);
sam("pd",f) = -dx0(f);
sam("mk",f) = -mk0(f);
sam("rk",f) = -vk0(f);
sam("pm",f) = -mx0(f);

sam("pm","import") = sum(f,m0(f)*(1+tm0));
sam("pfx","import") = -sum(f, m0(f));
sam("t","import") = -sum(f, m0(f)) * tm0;

sam("pfx","mn") = -sum(f, mnshare(f)*ir0(f));
sam("rb","mn") =   sum(f, mnshare(f)*ir0(f));

sam("pd","invest") = - sum(f,ix0(f) + fc0(f) + id0(f));
sam("rb","invest") = - sum(f,ir0(f));
sam("pm","invest") = - sum(f,im0(f));
sam("ps","invest") = sum(f,ix0(f)+fc0(f)+(1-r)*i0(f));

parameter ichk;
ichk(f) = (1-r)*i0(f) - ir0(f) - im0(f) - id0(f);
display ichk;

sam("mk","fd") = sum(f, mk0(f));
sam("pd","fd") = -c0;
sam("ps","fd") = -sum(f, ix0(f) + fc0(f) + (1-r)*i0(f));
sam("rb","fd") = sum(f, (1-mnshare(f))*ir0(f));
sam("pl","fd") = sum(f, l0(f));
sam("rk","fd") = sum(f, vk0(f));
sam("t", "fd") = sum(f, m0(f)) * tm0;

sam("rowsum",cols) = sum(rows, sam(rows,cols));
sam(rows,"colsum") = sum(cols, sam(rows,cols));
display sam;

abort$(smax((rows,cols), abs(sam("rowsum",cols))
                        +abs(sam(rows,"colsum"))) gt 1.e-5)
        "Benchmark SAM does not balance?", sam;

qref(t) = (1 + g)**(ord(t)-1);
pref(t) = (1 - r)**(ord(t)-1);

scalar  g0, gref;
g0 = tm0*sum(f,m0(f));
gref = g0*sum(t, pref(t)*qref(t));

uref    = (c0-g0) * sum(t, qref(t)*pref(t));

parameter chk;

chk = c0 + sum(f, (1-r)*i0(f) + ix0(f) + fc0(f)) - sum(f, l0(f) + (1-mnshare(f))*ir0(f) + mk0(f) + vk0(f)) - trev;

display chk;

$ontext

$model:romer

$sectors:
        u               ! Intertemporal utility
        gd              ! Government demand
	e(t)		! aggregate exports
	export(rr,t)	! bilateral export
	c(t)
        y(f,t)          ! Macro production (additively separable)
        x(f,t)          ! Aggregate intermediate
        i(f,t)$i0(f)    ! Investment (creation of new firms)
        n(f,t)          ! Number of firms
        m(f,t)          ! Imports
        kx(f,t)         ! capital stock in sector x
        ix(f,t)         ! investment in sector x
	rent(f)$ir0(f)

$commodities:
	prent(f)$ir0(f)
        pu              ! Utility price 
        pg              ! Public output
        p(t)            ! Output price
	pc(t)
	pe(t)		! export price
	pr(f,t)$ir0(f)
	pexport(rr,t)	! export price
        pm(f,t)         ! Import price
        rk(f,t)         ! Rental price on capital
        pk(f,t)         ! Price of capital
        pkt(f)          ! Price of terminal capital
        pkl(f,t)$klim(f,t) ! limit on firm entry

        pvfx		! real exchange rate
        pl(f,t)         ! Wage rate
        px(f,t)         ! Variety-adjusted price of X
        pf(f,t)$f0(f)   ! Firm value
        pft(f)$f0(f)    ! Price of terminal firms
	pxl(import,t)$firms(import)	! Upper bound on X firm entry
        mk(f,t)			! Markup value

$auxiliary:
        qadjust(f,t)    ! Quantity adjustment
        padjust(f,t)    ! Price adjustment
        tk(f)           ! Terminal capital
        tfirm(f)$f0(f)  ! Terminal firm 
        tau             ! Replacement tax rate
	ta		! Terminal asset value

$consumers:
        ra              ! Representative agent
	mn		! Multinational firms
        govt            ! Government
        entr(f,t)$(not crts)       ! Entrepreneur
        
*       Intertemporal optimization determines the time path of
*       consumption (and investment):

$prod:u   s:(1/theta)
        o:pu            q:uref			a:govt  n:tau$replace("c")
        i:pc(t)         q:((c0-g0)*qref(t))	p:pref(t) 
        
$prod:c(t)
	o:pc(t)		q:c0	
	i:p(t)		q:c0

$prod:gd   s:0
        o:pg            q:gref
        i:pc(t)         q:(g0*qref(t))

$prod:m(f,t)
        o:pm(f,t)	q:(mx0(f)+im0(f))
        i:pvfx		q:(pref(t)*m0(f))	a:govt  t:tm(f,t)
        
*       Macro production combines labor and intermediates to
*       produce output:

$prod:export(rr,t)
	o:pvfx			q:(sum(f,e0(f))*expshr(rr)*pwx(rr)*pref(t))	
	i:pexport(rr,t)		q:(sum(f,e0(f))*expshr(rr))	

$prod:e(t)  t:etaxx
	o:pexport(rr,t)		q:(sum(f,e0(f))*expshr(rr))	p:pref(t)
	i:pe(t)			q:(sum(f,e0(f)))		p:pref(t)

$prod:y(f,t)   s:1  t:etadx
        o:p(t)		q:d0(f) p:pref(t)  a:govt  n:tau$replace("y")
	o:pe(t)		q:e0(f) p:pref(t)  a:govt  n:tau$replace("y")
        i:pl(f,t)	q:l0(f) p:pref(t)
        i:px(f,t)	q:x0(f) p:pref(t)

*       Each unit of intermediate is produced at a marginal cost of
*       unity.  The output price is adjusted to account for variety
*       effects:

$prod:x(f,t)$(not crts)  s:1
        o:px(f,t)		q:x0(f)         a:ra    n:padjust(f,t)  m:-1
        i:pm(f,t)		q:mx0(f)        p:pref(t) a:entr(f,t) t:(1/alpha-1) 
        i:p(t)			q:dx0(f)        p:pref(t) a:entr(f,t) t:(1/alpha-1) 
        i:rk(f,t)		q:(rk0*kx0(f))  p:pref(t) a:entr(f,t) t:(1/alpha-1)

$prod:x(f,t)$crts  s:1
        o:px(f,t)		q:x0(f)         a:ra    n:padjust(f,t)  m:-1
        i:pm(f,t)		q:mx0(f)        p:pref(t) 
        i:p(t)			q:dx0(f)        p:pref(t) 
        i:rk(f,t)		q:(rk0*kx0(f))  p:pref(t) 
	i:mk(f,t)		q:mk0(f)	p:pref(t) 

$prod:kx(f,t)
        o:pk(f,t+1)             q:(lamda*kx0(f))
        o:pkt(f)$tlast(t)       q:(lamda*kx0(f))
        o:rk(f,t)               q:(rk0*kx0(f))  a:govt  n:tau$replace("k")
        o:pkl(f,t)$klim(f,t)    q:((1-lamda+kgrow)*kx0(f))
        i:pk(f,t)               q:kx0(f)

$prod:ix(f,t)
        o:pk(f,t+1)             q:ix0(f)
        o:pkt(f)$tlast(t)       q:ix0(f)
        i:p(t)                 q:ix0(f)
        i:pkl(f,t)$klim(f,t)    q:ix0(f)


*       Every firm at the start of period t earns a share of markup 
*       revenue and results in a firm in the following period:

$prod:n(f,t)
        o:pf(f,t+1)             q:f0(f)
        o:pft(f)$tlast(t)       q:f0(f)
        o:mk(f,t)               q:mk0(f)
        i:p(t)                  q:fc0(f)
        i:pf(f,t)               q:f0(f)         
	i:pxl(f,t)$import(f)	q:(1$firms(f))

*       Investment in period t produces a blueprint and a new
*       firm in period t+1:

$prod:i(f,t)$i0(f) s:1  g:0
        o:pf(f,t+1)		q:i0(f)
        o:pft(f)$tlast(t)	q:i0(f)
        i:p(t)			q:id0(f)  g:0
        i:pm(f,t)		q:im0(f)  g:0
	i:pr(f,t)		q:ir0(f)


$prod:rent(f)$ir0(f)
	o:pr(f,t)		q:(ir0(f)*qref(t))
	i:prent(f)		q:(sum(t,ir0(f)*qref(t)*pref(t)))

*       The representative agent sells labor services in each 
*       period, owns all firms in period 1 and purchases all 
*       firms in the post-terminal period.  Quantity adjustments
*       in the px(f,t) market account for the number varieties being
*       produced, but these have no budget effect because of 
*       associated price adjustments on the X sector output:

$demand:ra
	e:pxl(import,t)		q:(firms(import)*qref(t))

        e:pl(f,t)		q:l0(f)
	e:prent(f)		q:((1-mnshare(f))*sum(t,ir0(f)*qref(t)*pref(t)))

        e:pf(f,tfirst)		q:f0(f)
        e:pk(f,tfirst)		q:kx0(f)

        e:px(f,t)		q:x0(f)         r:qadjust(f,t)
        e:pft(f)$f0(f)		q:(-f0(f))      r:tfirm(f)
        e:pkt(f)		q:(-kx0(f))     r:tk(f)
	e:pvfx			q:(-1)		r:ta
        d:pu			q:uref

$demand:mn
	e:prent(f)		q:(mnshare(f)*sum(t,ir0(f)*qref(t)*pref(t)))
	d:pvfx

*	Terminal asset adjustment:

*	Baseline identity: c0 - sum(f, l0(f) + ir0(f))

$constraint:ta
	pvfx * ta =e= (1/(1-(1-r)*(1+g))) * sum(tlast, 
		  pc(tlast)*c(tlast)*c0
		- sum(f, pl(f,tlast) * l0(f)) 
		- sum(f, pr(f,tlast)*ir0(f)*qref(tlast)) 
*.		- sum(f, entr(f,tlast))
*.		- pc(tlast)*gd*qref(tlast)*g0
		)
		- sum(f, pkt(f) * tk(f) * kx0(f) + pft(f) * tfirm(f) * f0(f));

*.	pvfx * ta =e= (1/(1-(1-r)*(1+g))) * 
*.			sum(tlast, pc(tlast)*c(tlast)*c0
*.			- sum(f, entr(f,tlast))
*.			- sum(f, pl(f,tlast) * l0(f)) 
*.			- sum(f, pr(f,tlast)*ir0(f)*qref(tlast)) )
*.		- sum(f, pkt(f) * tk(f) * kx0(f) + pft(f) * tfirm(f) * f0(f));

$demand:govt
        d:pg            q:gref

$constraint:tau
        gd =e= 1;

$demand:entr(f,t)$(not crts)
        d:mk(f,t)       q:mk0(f)

$constraint:tfirm(f)$f0(f)
          sum(t$tlast(t+1), c(t)*i(f,t+1)  - i(f,t)*c(t+1)     )$primal
	+ sum(t$tlast(t+1), pft(f) * p(t) - pf(f,t+1) * p(t+1) )$dual =e= 0;

$constraint:tk(f)
          sum(t$tlast(t+1), c(t)*ix(f,t+1) - ix(f,t)*c(t+1)    )$primal
	+ sum(t$tlast(t+1), pkt(f) * p(t) - pk(f,t+1) * p(t+1) )$dual =e= 0;

$constraint:qadjust(f,t)
        qadjust(f,t) =e= x(f,t) * padjust(f,t);

$constraint:padjust(f,t)
	1 + padjust(f,t) =e= n(f,t)**(1/alpha - 1);

$offtext
$sysinclude mpsgeset romer

pu.l    = 1;
p.l(t) = pref(t);
pr.l(f,t) = pref(t);
pc.l(t) = pref(t);
pkl.l(f,t) = 0;
pm.l(f,t)    = pref(t);
pl.l(f,t) = pref(t)*qref(t);
px.l(f,t) = (p.l(t)/pl.l(f,t)**(1-alpha))**(1/alpha);
pe.l(t)   = pref(t);
pexport.l(rr,t)   = pref(t);
rk.l(f,t) = pref(t);
pk.l(f,t) = pref(t) / (1-r);
pf.l(f,t) = pref(t);
mk.l(f,t) = pref(t);
c.l(t)  = qref(t);
m.l(f,t)  = qref(t);
x.l(f,t)  = qref(t);
n.l(f,t)  = qref(t);
pxl.l(import,t) = 0;
e.l(t) = qref(t);
export.l(rr,t) = qref(t);
y.l(f,t)  = qref(t);
c.l(t) = qref(t);
i.l(f,t)  = qref(t);
ix.l(f,t) = qref(t);
kx.l(f,t) = qref(t);
padjust.l(f,t) = n.l(f,t)**(1/alpha - 1) - 1;
qadjust.l(f,t) = qref(t)**(1/alpha) - qref(t);
loop(tlast,
        pft.l(f)   = (1-r) * pref(tlast);
        tfirm.l(f) = qref(tlast) * (1 + g);
        pkt.l(f)   = pref(tlast);
        tk.l(f)    = qref(tlast) * (1 + g);
);

padjust.lo(f,t) = -0.8;
tau.lo = -0.99;

ta.l  = 0;
ta.lo = -inf;
ta.fx = 0;

*       Check benchmark consistency:

* [testing repository: commented out, a check of the benchmark or a solution]
* romer.iterlim = 0;
* $include ROMER.GEN
* solve romer using mcp;
* romer.iterlim = 8000;

parameter       ev      equivalent variation in income;

scalar	rho	Elasticity parameter, 
	gterm	Terminal growth rate, 
	g2010	Average consumption growth through 2010
	g2050	Average consumption growth through 2050
	cterm	Terminal consumption (% change from baseline), 
	evtotal	EV from 1997 to infinity
	ev2050	EV from 1997 to 2050,
	evpost	EV in terminal period (% change from baseline), 
	theta_m	Consumption share in infinite-horizon welfare;


*       Assign an initial value to the replacement
*       tax to avoid singularity at the initial basis:

tau.l = 0.1;

*	Apply the policy shock:

$if not %fta%==gft tm("%fta%",tm_reform) = %tariff%;
$if     %fta%==gft tm(f,tm_reform)       = %tariff%;

$if not %fta%==gft pwx("%fta%") = 1 + 0.01 * access;
$if     %fta%==gft pwx(rr)      = 1 + 0.01 * access;

$if not %variety%==yes padjust.fx(f,t) = padjust.l(f,t);

option solprint=off;

qadjust.up(f,t) = +inf;
qadjust.lo(f,t) = -inf;
qadjust.fx(f,tfirst) = 0;
padjust.fx(f,tfirst) = 0;
$include ROMER.GEN
solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

*	relax the growth limit gradually:

while ( smax(klim(f,t),pkl.l(f,t)),
  kgrow = kgrow + 0.01;
$include ROMER.GEN
  solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';
);

option solprint=on;
dual=0;
primal=1;
$include ROMER.GEN
solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

ev2050 = 100 * (u.l - 1);
rho = 1 - theta;
gterm = sum(t$tlast(t+1), c.l(t+1)/c.l(t) - 1);
cterm = ( (r-g) / (1+r-(1+g) * ((1+gterm)/(1+g))**rho) )**(1/rho);
theta_m = 1 - ((1-r)*(1+g))**card(t);
loop(tlast,
  evpost = cterm * (1+gterm) * c.l(tlast)/((1+g)*qref(tlast));
);
evtotal = 100 * ((theta_m*u.l**rho+(1-theta_m)*evpost**rho)**(1/rho)-1);

gterm = 100 * gterm;
g2010 = 100 * (c.l("2010")**(1/13.0) - 1);
g2050 = 100 * (c.l("2050")**(1/53.0) - 1);

*	Convert CTERM to a percentage for reporting:

cterm = 100 * (cterm-1);

* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output evtotal
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output theta_m
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output cterm
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output ev2050
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output evpost
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output gterm
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output g2010
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output g2050

parameter	tk_l, tfirm_l;
tk_l(f) = tk.l(f);
tfirm_l(f) = tfirm.l(f);
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output tk_l f
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi output tfirm_l f

parameter
        consum          Consumption
	output		Gross output
	exports		Aggregate exports
        intrate         Domestic interest rate
        g_consum        Growth rate in consumption 
	tfp		Total factor productivity index
	g_tfp		Growth rate in total factor productivity
	nfirm		Numbers of firms (total)
	nmfirm		Number of importing firms
        nfirm_d         Numbers of domestic firms -- percent change from steady-state value
	nfirm_N         Numbers of NAFTA firms -- percent change from steady-state value
	nfirm_M         Numbers of Mercosur firms -- percent change from steady-state value
	nfirm_R         Numbers of ROW firms -- percent change from steady-state value
        invest          Investment (new firm creation) -- percent change from steady-state value
        invest_d        Investment (domestic firms) -- percent change from steady-state value
        invest_n        Investment (NAFTA firms) -- percent change from steady-state value
        invest_m        Investment (Mercosur firms) -- percent change from steady-state value
        invest_r        Investment (ROW firms) -- percent change from steady-state value
        vfirm_d         Domestic firm stock value -- percentage change from steady-state 
        vfirm_n         NAFTA firm stock value -- percentage change from steady-state 
        vfirm_m         Mercosur firm stock value -- percentage change from steady-state 
        vfirm_r         ROW firm stock value -- percentage change from steady-state 
        wages           Labor earnings -- percentage change from steady-state 
        rxr             Real exchange rate;

consum(t) = 100*(c.l(t)/qref(t) - 1);
output(t) = 100 * (sum(f, y.l(f,t)*(d0(f)+e0(f))) / (qref(t)*sum(f,d0(f)+e0(f))) - 1);
intrate(t)$p.l(t+1) = 100 * (1- p.l(t+1)/p.l(t));
tfp(t) = sum(f, mktshr(f)*(padjust.l(f,t)+1)**alpha)**(1/(1-alpha));
loop(t$(not tlast(t)),	g_consum(t) = 100 * (c.l(t+1)/c.l(t) - 1);
			g_tfp(t) = 100 * (tfp(t+1)/tfp(t)-1); );
loop(t$tlast(t+1),	g_consum(t+1)   = g_consum(t);
			g_tfp(t+1) = g_tfp(t); );

nfirm(t)   = 100 * (sum(f, n.l(f,t)*mktshr(f))/sum(f,mktshr(f)*qref(t)) - 1);
nmfirm(t)  = 100 * (sum(rr, n.l(rr,t)*mktshr(rr))/sum(rr,mktshr(rr)*qref(t)) - 1);
nfirm_d(t) = 100 * (n.l("d",t)/qref(t) - 1);
nfirm_n(t) = 100 * (n.l("nafta",t)/qref(t) - 1);
nfirm_m(t) = 100 * (n.l("mercosur",t)/qref(t) - 1);
nfirm_r(t) = 100 * (n.l("row",t)/qref(t) - 1);

invest_d(t)$f0("d") = 100 * (i.l("d",t)/qref(t) - 1);
invest_m(t)$f0("nafta") = 100 * (i.l("nafta",t)/qref(t) - 1);
invest_n(t)$f0("mercosur") = 100 * (i.l("mercosur",t)/qref(t) - 1);
invest_r(t)$f0("row") = 100 * (i.l("row",t)/qref(t) - 1);
invest(t) = 100 * ( sum(f, ix.l(f,t)*ix0(f) + i.l(f,t)*(id0(f)+im0(f))) /
                    (qref(t)*sum(f,ix0(f)+id0(f)+im0(f))) - 1);

vfirm_d(t)$f0("d")  = 100 * ( pf.l("d",t)*n.l("d",t) / (p.l(t)*qref(t)) - 1);
vfirm_m(t)$f0("mercosur")  = 100 * ( pf.l("mercosur",t)*n.l("mercosur",t) / (p.l(t)*qref(t)) - 1);
vfirm_n(t)$f0("nafta")  = 100 * ( pf.l("nafta",t)*n.l("nafta",t) / (p.l(t)*qref(t)) - 1);
vfirm_r(t)$f0("row")  = 100 * ( pf.l("row",t)*n.l("row",t) / (p.l(t)*qref(t)) - 1);

wages(t)  = 100 * (sum(f,pl.l(f,t)*l0(f)/p.l(t)) / sum(f,qref(t)*l0(f)) - 1);

rxr(t) = 100 * (pvfx.l * pref(t) / p.l(t) - 1);

* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot consum t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot output t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot intrate t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot g_tfp t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot nfirm   t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot nmfirm   t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot nfirm_d t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot nfirm_n t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot nfirm_m t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot nfirm_r t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot invest t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot invest_d t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot wages t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $libinclude cgi plot rxr t tl
