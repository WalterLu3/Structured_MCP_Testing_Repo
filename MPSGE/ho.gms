*! title: Simple 2x2 Heckscher-Ohlin Model With Autarchic Equilibria
*! source: MCPLIB, ho
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of ho.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* Run 1 is the free-trade equilibrium; runs 2-7 add a trade cost of 0, 0.04, ...,
* 0.2 with the home wage as numeraire, each starting from the run before.
* Instances, selected with --run (default 1):
*   run=1  free trade
*   run=2  trade cost 0.00
*   run=3  trade cost 0.04
*   run=4  trade cost 0.08
*   run=5  trade cost 0.12
*   run=6  trade cost 0.16
*   run=7  trade cost 0.20
$if not set run $set run 1
$ifE (%run%<1)or(%run%>7) $abort --run must be between 1 and 7
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$title  Simple 2x2 Heckscher-Ohlin Model With Autarchic Equilibria

set     r       Regions /h,f/,
        g       Goods   /x,y/;

alias (r,rr)

parameter       alpha(g)        Technology parameter
                l(r)            Labor endowment
                k(r)            Capital endowment;

alpha(g) = uniform(0,1);
l(r) = uniform(0,2);
k(r) = uniform(0,2);

scalar          trdcost         Iceberg trade cost coefficient /0/;

$ontext

$model:ho2x2

$sectors:
        y(g,r)
        e(g,r,rr)

$commodities:
        p(g,r)
        w(r)
        rk(r)

$consumers:
        ra(r)

$prod:y(g,r)  s:1
        o:p(g,r)        q:1
        i:w(r)          q:alpha(g)
        i:rk(r)         q:(1-alpha(g))

$prod:e(g,r,rr)
        o:p(g,rr)       q:1
        i:p(g,r)        q:(1.001+trdcost)

$demand:ra(r)  s:1
        e:w(r)          q:l(r)
        e:rk(r)         q:k(r)
        d:p(g,r)        q:1

$offtext
$sysinclude mpsgeset ho2x2

$include HO2X2.GEN
solve ho2x2 using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

scalar t0;

t0 = sum((g,r,rr), e.l(g,r,rr));

w.fx("h") = 1;

set     costlvl /0*5/;

parameter       pratio(costlvl,*)       Admissible Scale Factor on F Prices
                cost(costlvl)           Trade cost;

loop(costlvl,

        trdcost = 0.2 * (ord(costlvl)-1)/(card(costlvl)-1);
        cost(costlvl) = trdcost;

$include HO2X2.GEN
        solve ho2x2 using mcp;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

        pratio(costlvl,"trade") = sum((g,r,rr), e.l(g,r,rr))/t0 + eps;
        pratio(costlvl,"max") = smin(g, p.l(g,"h")*(1.001+trdcost)/p.l(g,"f"));
        pratio(costlvl,"min") = smax(g, p.l(g,"h")/((1.001+trdcost)*p.l(g,"f")));

);
