*! title: Variant of Romer's model with imported intermediates
*! source: MCPLIB, romer2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: MCP
*! tags: fixed-vars
* Testing repository version of romer2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Options are declared through Rutherford's CGI web interface (cgi.gms) in MCPLIB; each 'cgi
* input' line is replaced by what cgi.gms does outside the web interface, $if not setglobal
* name $setglobal name default, and its output and plot calls are commented out.
* The file cap9 it includes (setting tariff) is folded in.
* The benchmark check (a solve with iterlim = 0) is commented out.
* Run 1 applies the tariff reform; the following runs relax the growth limit in five steps.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  tariff reform
*   run=2  growth limit relaxed, step 1
*   run=3  growth limit relaxed, step 2
*   run=4  growth limit relaxed, step 3
*   run=5  growth limit relaxed, step 4
*   run=6  growth limit relaxed, step 5
*   run=7  growth limit relaxed, step 6
$if not set run $set run 1
$ifE (%run%<1)or(%run%>7) $abort --run must be between 1 and 7
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$title  Variant of Romer's model with imported intermediates
* --- begin cap9 (folded in from the MCPLIB data file)
$setglobal tariff 0.05
* --- end cap9
*       Policy parameters:

* Balance of payments constraint
$if not setglobal bopcon $setglobal bopcon no
* Product variety effects
$if not setglobal variety $setglobal variety yes
* Remove imperfect competition
$if not setglobal crts $setglobal crts no
* Spill-over elasticity
$if not setglobal gamma $setglobal gamma 0

* Baseline equilibrium interest rate
$if not setglobal r $setglobal r 0.05
* Baseline equilibrium growth rate
$if not setglobal g $setglobal g 0.02
* Baseline import tariff
$if not setglobal tm0 $setglobal tm0 0.2
* Tariff rate following reform
$if not setglobal tariff $setglobal tariff 0.1
* Replacement tax instrument
$if not setglobal replace $setglobal replace c

* Benchmark intermediate value share
$if not setglobal alpha $setglobal alpha 0.66
* Import share of intermediate demand
$if not setglobal thetai $setglobal thetai 0.5
* Import share of final demand
$if not setglobal thetaf $setglobal thetaf 0.2
* Elasticity of transformation -- domestic v. export
$if not setglobal etadx $setglobal etadx 1
* Elasticity of substitution -- domestic v. imports 
$if not setglobal esubdm $setglobal esubdm 1
* Congestion parameter
$if not setglobal congest $setglobal congest 0.1
* Year of tariff reform implementation
$if not setglobal reform_yr $setglobal reform_yr 1997

*----------------------------------------------------------------------

set     cols  SAM columns /y, d, m, import, invest, fd, colsum/
        rows  SAM rows    /pd, pm, px, ps, pfx, pl, rk, mk, t, rowsum/;

set     tax_instr /c, k, y, cm, d, m/;
set     replace(tax_instr)  Replacement tax instrument /%replace%/;

set     f(tax_instr)    firms / d domestic, m imports/,
        d(f)          / d /;

*----------------------------------------------------------------------
*       Input parameters are listed here:

set     t               time periods /1997*2050/,
        tm_reform(t)    time period of reform /%reform_yr%*2050/;

scalar  
        r       Baseline equilibrium interest rate	/ %r% /
        g       Baseline equilibrium growth rate	/ %g% /
        bopcon  Balance of payments constraint         
        congest Congestion parameter (0=standard Romer) / %congest% /
        etadx   Elasticity of transformation (d vs x)   / %etadx% /
        esubdm  Elasticity of substitution (d vs m)     / %esubdm% /
        gamma   Elasticity of spill-over                / %gamma%/
        alpha   Intermediate value share                / %alpha% /
        thetaf  Import share of final demand            / %thetaf% /
        thetai  Import share of intermediate demand     / %thetai% /
	crts	Switch for CRTS submodel		

        tm0     Baseline import tariff                 / %tm0% /
        kgrow   upper bound on firm growth              / 0.05 /
        theta   inverse intertemporal elasticity        / 2   /
        lamda   capital survival share                  / 0.93/;

bopcon = 1$(%bopcon%);
crts = 1$(%crts%);

parameter
        kvs(f)  Capital value share in X                /d 0.5,  m 0.25/
        mvs(f)  Import value share in X                 /d   0,  m 0.75/
        fcshr(f) Fixed cost share of markup revenue     /d 0.1,  m 0.9/,
        mvsi(f) Import value share of investment        /d 0.5,  m 0.75/;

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
        m0      Aggregate base year imports (net of tariff),
        dx0(f)  domestic inputs to intermediate by firm, 
        cd0     base year consumption (domestic),
        cm0     base year consumption (imports);

set     tl(t)           decades /2000,2010,2020,2030,2040,2050/
        tfirst(t)       initial period
        tlast(t)        terminal period
        klim(f,t)       investment limits;

alias (f,ff), (t,tt);
tfirst(t) = yes$(ord(t) eq 1);
tlast(t) = yes$(ord(t) eq card(t));

parameter
	icost(t,f)
        pref(t) reference price,
        qref(t) reference quantity,
        year(t) numeric value of year,
        f0(f)   base year value of firm equity, 
        fc0(f)  recuring fixed cost of operation,
        i0(f)   base year new firm creation, 
        id0(f)  firm creation demand for domestic inputs, 
        im0(f)  firm creation demand for imported inputs,
        ix0(f)  base year investment in X-sector capital,
        kx0(f)  base year physical capital stock in X
        tm(t)   time path of tariffs,
        mkchk    cross check of markup revenue (should be all zero)
        sam(*,*)        Base year social accounting matrix;

scalar  c0      base year final consumption (domestic plust imports),
        rk0     net rate of return to capital (bae year user cost)
        uref    reference utility level
        trev    Base year tariff revenue
        invst   Base year investment;

icost(t,f) = 1;
year(t) = 1996 + ord(t);

*       Only apply investment limits in the first 10 years:

klim(f,t) = no;
klim("m",t)$(year(t) le 2010) = yes;

*------------------- Benchmarking algebra is here ----------------------

mktshr("m") = thetai;
mktshr("d") = 1-thetai;
x0(f) = mktshr(f) *    alpha;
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
id0(f) = (1-mvsi(f)) * i0(f) * (1-r);
im0(f) =    mvsi(f)  * i0(f) * (1-r);

display g, f0, id0, im0;

ix0(f)  = kx0(f) * (g + 1 - lamda);
display ix0;

invst = sum(f, im0(f)+id0(f)+ix0(f)+fc0(f)-mk0(f)-vk0(f));
trev = tm0 * (sum(f,mx0(f)+im0(f))+thetaf*(1-alpha-invst))/(1+tm0*(1-thetaf));

*       Calibrate final consumption of imports and domestic demand:

cm0 =    thetaf *(1-alpha-invst+trev);
cd0 = (1-thetaf)*(1-alpha-invst+trev);
c0      = cd0 + cm0;

*       Domestic output:

d0(f) = mktshr(f) * (cd0 + sum(ff, dx0(ff) + fc0(ff) + id0(ff) + ix0(ff)));

*       Calibrate export levels to assure base year capital account balance:

e0(f) = mktshr(f) * (cm0 + sum(ff, mx0(ff) + im0(ff))) / (1+tm0);
m0     = sum(f, e0(f));
tm(t)   = tm0;

*       Generate a report of base year social accounts:

sam("pd","y")  =  sum(f, d0(f));
sam("px","y")  = -sum(f, x0(f));
sam("pfx","y") =  sum(f, e0(f));
sam("pl","y")  = -sum(f, l0(f));

sam("px",f) = x0(f);
sam("pd",f) = -dx0(f);
sam("mk",f) = -mk0(f);
sam("rk",f) = -vk0(f);
sam("pm",f) = -mx0(f);

sam("pm","import") = m0*(1+tm0);
sam("pfx","import") = -sum(f, e0(f));
sam("t","import") = -sum(f, e0(f)) * tm0;

sam("pd","invest") = - sum(f,ix0(f) + fc0(f) + id0(f));
sam("pm","invest") = - sum(f,im0(f));
sam("ps","invest") = sum(f,ix0(f)+fc0(f)+id0(f)+im0(f));

sam("mk","fd") = sum(f, mk0(f));
sam("pd","fd") = -cd0;
sam("pm","fd") = -cm0;
sam("ps","fd") = -sum(f, ix0(f) + fc0(f) + id0(f) + im0(f));
sam("pl","fd") = sum(f, l0(f));
sam("rk","fd") = sum(f, vk0(f));
sam("t", "fd")  = sum(f, e0(f)) * tm0;
sam("rowsum",cols) = sum(rows, sam(rows,cols));
sam(rows,"colsum") = sum(cols, sam(rows,cols));
display sam;
abort$(smax((rows,cols), abs(sam("rowsum",cols))
                        +abs(sam(rows,"colsum"))) gt 1.e-5)
        "Benchmark SAM does not balance?", sam;

qref(t) = (1 + g)**(ord(t)-1);
pref(t) = (1 - r)**(ord(t)-1);

scalar  g0, gref;
g0 = tm0*m0;
gref = g0*sum(t, pref(t)*qref(t));

uref    = (c0-g0) * sum(t, qref(t)*pref(t));

$ontext

$model:romer

$sectors:
        u               ! Intertemporal utility
        gd              ! Government demand
        y(f,t)          ! Macro production (additively separable)
        x(f,t)          ! Aggregate intermediate
        i(f,t)$i0(f)    ! Investment (creation of new firms)
        n(f,t)          ! Number of firms
        c(t)            ! Consumption 
        m(t)            ! Imports
        kx(f,t)         ! capital stock in sector x
        ix(f,t)         ! investment in sector x

$commodities:
        pu              ! Utility price 
        pg              ! Public output
        pd(t)           ! Domestic output price
        pc(t)           ! Consumption price
        pm(t)           ! Import price
        rk(f,t)         ! Rental price on capital
        pk(f,t)         ! Price of capital
        pkt(f)          ! Price of terminal capital
        pkl(f,t)$klim(f,t) ! limit on firm entry

        pfx(t)$bopcon   ! Foreign exchange
        pvfx$(not bopcon)
        pl(f,t)         ! Wage rate
        px(f,t)         ! Variety-adjusted price of X
        pf(f,t)$f0(f)   ! Firm value
        pft(f)$f0(f)    ! Price of terminal firms
        mk(f,t)         ! Markup value

$auxiliary:
        qadjust(f,t)    ! Quantity adjustment
        padjust(f,t)    ! Price adjustment
        tfirm(f)$f0(f)  ! Terminal firm price
        tk(f)           ! Terminal capital
        tfirmp(f)$f0(f)  ! Terminal firm price
        tkp(f)           ! Terminal capital
        tau             ! Replacement tax rate
        s(t)$gamma	! Spill-over effect
        spill(t)$gamma  ! 

$consumers:
        ra              ! Representative agent
        govt            ! Government
        entr(f,t)$(not crts)       ! Entrepreneur
        
*       Intertemporal optimization determines the time path of
*       consumption (and investment):

$prod:u   s:(1/theta)
        o:pu            q:uref			a:govt  n:tau$replace("c")
        i:pc(t)         q:((c0-g0)*qref(t))	p:pref(t) 
        
$prod:gd   s:0
        o:pg            q:gref
        i:pc(t)         q:(g0*qref(t))

$prod:c(t) s:esubdm
        o:pc(t)         q:c0
        i:pd(t)         q:cd0   p:pref(t)
        i:pm(t)         q:cm0   p:pref(t)       a:govt n:tau$replace("cm")

$report:
        v:cd(t) i:pd(t) prod:c(t)
        v:cm(t) i:pm(t) prod:c(t)

$prod:m(t)
        o:pm(t)                 q:(cm0+sum(f,mx0(f)+im0(f)))
        i:pfx(t)$bopcon         q:m0            a:govt  t:tm(t)
        i:pvfx$(not bopcon)     q:(pref(t)*m0)  a:govt  t:tm(t)
        
*       Macro production combines labor and intermediates to
*       produce output:

$prod:y(f,t)   s:1  t:etadx
        o:pd(t)                 q:d0(f) p:pref(t)       a:govt  n:tau$(replace("y")+replace(f))
        o:pfx(t)$bopcon         q:e0(f) p:pref(t)       a:govt  n:tau$(replace("y")+replace(f))
        o:pvfx$(not bopcon)     q:(pref(t)*e0(f)) p:1   a:govt  n:tau$(replace("y")+replace(f))
        i:pl(f,t)		q:l0(f) p:pref(t)
        i:px(f,t)		q:x0(f) p:pref(t)

$report:
	v:export(f,t)$bopcon		o:pfx(t)	prod:y(f,t)
	v:export(f,t)$(not bopcon)	o:pvfx		prod:y(f,t)

*       Each unit of intermediate is produced at a marginal cost of
*       unity.  The output price is adjusted to account for variety
*       effects:

$prod:x(f,t)$(not crts)  s:1
        o:px(f,t)		q:x0(f)         a:ra    n:padjust(f,t)  m:-1
        i:pm(t)			q:mx0(f)        p:pref(t) a:entr(f,t) t:(1/alpha-1) 
        i:pd(t)			q:dx0(f)        p:pref(t) a:entr(f,t) t:(1/alpha-1) 
        i:rk(f,t)		q:(rk0*kx0(f))  p:pref(t) a:entr(f,t) t:(1/alpha-1)

$prod:x(f,t)$crts  s:1
        o:px(f,t)		q:x0(f)         a:ra    n:padjust(f,t)  m:-1
        i:pm(t)			q:mx0(f)        p:pref(t) 
        i:pd(t)			q:dx0(f)        p:pref(t) 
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
        i:pd(t)                 q:ix0(f)
        i:pkl(f,t)$klim(f,t)    q:ix0(f)


*       Every firm at the start of period t earns a share of markup 
*       revenue and results in a firm in the following period:

$prod:n(f,t)
        o:pf(f,t+1)             q:f0(f)
        o:pft(f)$tlast(t)       q:f0(f)
        o:mk(f,t)               q:mk0(f)
        i:pd(t)                 q:fc0(f)
        i:pf(f,t)               q:f0(f)         

*       Investment in period t produces a blueprint and a new
*       firm in period t+1:

$prod:i(f,t)$i0(f)
        o:pf(f,t+1)		q:i0(f)
        o:pft(f)$tlast(t)	q:i0(f)
        i:pd(t)$d(f)		q:(icost(t,f)*id0(f))	a:ra    n:s(t)$gamma  m:(-1)$gamma
        i:pm(t)$d(f)		q:(icost(t,f)*im0(f))	a:ra    n:s(t)$gamma  m:(-1)$gamma
        i:pd(t)$(not d(f))	q:(icost(t,f)*id0(f))
        i:pm(t)$(not d(f))	q:(icost(t,f)*im0(f))

$constraint:spill(t)$gamma
	spill(t) =e= s(t) * i("d",t);

$constraint:s(t)$gamma
	s(t) =e= 1 - exp(-gamma*(0.5*(n("m",t)+n("m",t+1)+
			              (2*n("m",t)-n("m",t-1))$tlast(t))/qref(t)-1));

*.	s(t) =e= gamma * log(n("m",t)/qref(t));*.


*       The representative agent sells labor services in each 
*       period, owns all firms in period 1 and purchases all 
*       firms in the post-terminal period.  Quantity adjustments
*       in the px(f,t) market account for the number varieties being
*       produced, but these have no budget effect because of 
*       associated price adjustments on the x sector output:

$demand:ra
        e:pd(t)$gamma		q:id0("d")      r:spill(t)
        e:pm(t)$gamma		q:im0("d")      r:spill(t)
        e:pl(f,t)		q:l0(f)
        e:pf(f,tfirst)		q:f0(f)
        e:pk(f,tfirst)		q:kx0(f)
        e:px(f,t)		q:x0(f)         r:qadjust(f,t)
        e:pft(f)$f0(f)		q:(-f0(f))      r:tfirm(f)
        e:pft(f)$f0(f)		q:(-f0(f))      r:tfirmp(f)
        e:pkt(f)		q:(-kx0(f))     r:tk(f)
        e:pkt(f)		q:(-kx0(f))     r:tkp(f)
        d:pu			q:uref

$demand:govt
        d:pg            q:gref

$constraint:tau
        gd =e= 1;

$demand:entr(f,t)$(not crts)
        d:mk(f,t)       q:mk0(f)

*	Two sets of constraints: primal and dual:

$constraint:tfirm(f)$f0(f)
	sum(t$tlast(t+1), pft(f) * pc(t) - pf(f,t+1) * pc(t+1)) =e= 0;

$constraint:tk(f)
	sum(t$tlast(t+1), pkt(f) * pc(t) - pk(f,t+1) * pc(t+1)) =e= 0;

$constraint:tfirmp(f)$f0(f)
        sum(t$tlast(t+1), c(t)*i(f,t+1)- i(f,t)*c(t+1)) =e= 0;

$constraint:tkp(f)
        sum(t$tlast(t+1), c(t)*ix(f,t+1)- ix(f,t)*c(t+1)) =e= 0;

$constraint:qadjust(f,t)
        qadjust(f,t) =e= x(f,t) * padjust(f,t);

$constraint:padjust(f,t)
        padjust(f,t) =e= qref(t)**(1/alpha-1) * 
                ((1-congest)*n(f,t)/qref(t) + congest)**(1/alpha-1) - 1;

$offtext
$sysinclude mpsgeset romer

pu.l    = 1;
pd.l(t) = pref(t);
pkl.l(f,t) = 0;
pc.l(t)    = pref(t);
pfx.l(t)   = pref(t);
pvfx.l     = 1;
pm.l(t)    = pref(t);
pl.l(f,t) = pref(t)*qref(t);
px.l(f,t) = (pd.l(t)/pl.l(f,t)**(1-alpha))**(1/alpha);
rk.l(f,t) = pref(t);
pk.l(f,t) = pref(t) / (1-r);
pf.l(f,t) = pref(t);
mk.l(f,t) = pref(t);
m.l(t)  = qref(t);
x.l(f,t)  = qref(t);
n.l(f,t)  = qref(t);
y.l(f,t)  = qref(t);
c.l(t) = qref(t);
i.l(f,t)  = qref(t);
ix.l(f,t) = qref(t);
kx.l(f,t) = qref(t);
s.l(t) = 0;
spill.l(t) = 0;
padjust.l(f,t) = n.l(f,t)**(1/alpha - 1) - 1;
qadjust.l(f,t) = qref(t)**(1/alpha) - qref(t);
loop(tlast,
        pft.l(f)   = (1-r) * pref(tlast);
        tfirm.l(f) = qref(tlast) * (1 + g);
        pkt.l(f)   = pref(tlast);
        tk.l(f)    = qref(tlast) * (1 + g);
);

padjust.lo(f,t) = -0.8;

spill.lo(t) = 0;
s.lo(t) = -inf;
s.up(t) = +inf;
tau.lo = -0.99;

*       Check benchmark consistency:

* [testing repository: commented out, a check of the benchmark or a solution]
* romer.iterlim = 0;
* $include ROMER.GEN
* solve romer using mcp;
* romer.iterlim = 8000;

tfirm.lo(f) = -inf;
tk.lo(f) = -inf;

*       Assign an initial value to the replacement
*       tax to avoid singularity at the initial basis:

tau.l = 0.1;

*	Apply the policy shock:

tm(tm_reform) = %tariff%;

$if not %variety%==yes padjust.fx(f,t) = padjust.l(f,t);

bopcon = 1;

qadjust.up(f,t) = +inf;
qadjust.lo(f,t) = -inf;

$include ROMER.GEN
solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

*	Do a solution without balance of payments
*	constraints:

bopcon = 1$(%bopcon%);
if (not bopcon,
$include ROMER.GEN
	solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

);


*	relax the growth limit gradually:

set iter /1*5/;

loop(iter,
*while ( smax(klim(f,t),pkl.l(f,t)),
  kgrow = kgrow + 0.01;
$include ROMER.GEN
  solve romer using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';
);

display tm;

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
* $batinclude cgi output evtotal
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output theta_m
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output cterm
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output ev2050
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output evpost
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output gterm
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output g2010
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi output g2050

parameter
        consum          Consumption
	output		Gross output
	exports		Aggregate exports
        intrate         Domestic interest rate
        g_consum        Growth rate in consumption 
	tfp		Total factor productivity index
	g_tfp		Growth rate in total factor productivity
        nfirm_d         Numbers of domestic firms -- percent change from steady-state value
        nfirm_m         Numbers of importing firms -- percent change from steady-state value
        invest          Investment (new firm creation) -- percent change from steady-state value
        invest_d        Investment (domestic firms) -- percent change from steady-state value
        invest_m        Investment (importing firms) -- percent change from steady-state value
        vfirm_m         Importing firm stock value -- percentage change from steady-state 
        vfirm_d         Domestic firm stock value -- percentage change from steady-state 
        wages           Labor earnings -- percentage change from steady-state 
        rxr             Real exchange rate;

consum(t) = 100*(c.l(t)/qref(t) - 1);
output(t) = 100 * (sum(f, y.l(f,t)*(d0(f)+e0(f))) / (qref(t)*sum(f,d0(f)+e0(f))) - 1);
exports(t) = 100 * (sum(f, export.l(f,t)) / (qref(t)*sum(f,e0(f))) - 1);
intrate(t)$pc.l(t+1) = 100 * (1- pc.l(t+1)/pc.l(t));
tfp(t) = sum(f, mktshr(f)*(padjust.l(f,t)+1)**alpha)**(1/(1-alpha));
loop(t$(not tlast(t)),	g_consum(t) = 100 * (c.l(t+1)/c.l(t) - 1);
			g_tfp(t) = 100 * (tfp(t+1)/tfp(t)-1); );
loop(t$tlast(t+1),	g_consum(t+1)   = g_consum(t);
			g_tfp(t+1) = g_tfp(t); );

nfirm_d(t) = 100 * (n.l("d",t)/qref(t) - 1);
nfirm_m(t) = 100 * (n.l("m",t)/qref(t) - 1);

invest_d(t)$f0("d") = 100 * (i.l("d",t)/qref(t) - 1);
invest_m(t)$f0("m") = 100 * (i.l("m",t)/qref(t) - 1);
invest(t) = 100 * ( sum(f, ix.l(f,t)*ix0(f) + i.l(f,t)*(id0(f)+im0(f))) /
                    (qref(t)*sum(f,ix0(f)+id0(f)+im0(f))) - 1);

vfirm_d(t)$f0("d")  = 100 * ( pf.l("d",t)*n.l("d",t) / (pc.l(t)*qref(t)) - 1);
vfirm_m(t)$f0("m")  = 100 * ( pf.l("m",t)*n.l("m",t) / (pc.l(t)*qref(t)) - 1);

wages(t)  = 100 * (sum(f,pl.l(f,t)*l0(f)/pc.l(t)) / sum(f,qref(t)*l0(f)) - 1);

rxr(t)$bopcon = 100 * (pfx.l(t) / pd.l(t) - 1);
rxr(t)$(not bopcon) = 100 * ((pref(t)*pvfx.l) / pd.l(t)  - 1);

* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot consum t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot output t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot exports t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot intrate t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot g_tfp t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot nfirm_d t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot nfirm_m t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot invest t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot invest_d t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot wages t tl
* [testing repository: commented out, output to Rutherford's CGI web interface (cgi.gms)]
* $batinclude cgi plot rxr t tl

display tk.l;
