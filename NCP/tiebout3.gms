*! title: Simple Tiebout Model of Household Location with Public Provision
*! source: MCPLIB, tiebout3
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of tiebout3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Thomas Rutherford, in a message to Randall Walsh and Michael Ferris quoted below.
* The two solves are instances: the benchmark equilibrium, and the equilibrium after a
* random change in public provision, started from the benchmark.
* Instances, selected with --run (default 1):
*   run=1  benchmark equilibrium
*   run=2  public provision scaled by uniform(0.5, 1.5)
* [testing repository: email addresses and telephone numbers in the comments are removed.]
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
$ontext
Subject: sorting model
Date: Thu, 14 Mar 2002 13:26:23 -0700
From: "Thomas F. Rutherford" [address removed]
To: Randall Walsh [address removed]
CC: Michael Ferris [address removed]

Randy:

Here is the sorting model that I told you about.  I am having some
trouble solving it in higher dimensions.  This may be easily correctable
by setting the right switches for the MCP solver PATH.  I am therefore
sending a copy of the model along to Michael Ferris who will find this
an interesting problem.

-- Tom

p.s.  Michael: The solution of a single equilibrium is not really what
Randy is interested in -- he wants to optimize over the space of utility
parameters to estimate this model for empirical applications; i.e., he
wants this model to be inside an MPEC.  Before he can do that, we need
to improve robustness of the core model.

--
Thomas F. Rutherford                    Department of Economics
Phone [number removed]                    University of Colorado
Fax [number removed]                      Boulder, CO 80309-0256
[address removed]                 http://debreu.colorado.edu
$offtext

$title  Simple Tiebout Model of Household Location with Public Provision

set     h       Households      /h1*h20/,
        r       Regions         /r1*r40/;

scalar  beta            Housing value share /0.3/;

parameters
        alpha(h)        Valuation parameter for public goods
        sigma(h)        Elasticity parameter for public goods
        rho(h)          Primal elasticity parameter
        y(h)            Per-household income level
        n(h)            Number of households
        g(r)            Public provision by region
        k(r)            Housing capital by region;

*       For the current analysis we simply use random data:

alpha(h) = uniform(0.01, 0.20);
sigma(h) = uniform(0.2, 0.8);
rho(h) = 1 - 1/sigma(h);
y(h) = uniform(0.5, 2);
n(h) = uniform(1,10);
g(r) = uniform(0,1);
k(r) = uniform(0.5,4);

positive
variables
        p(r)            Rental price of housing
        u(h,r)          Per-household utility index
        m(h,r)          Number of residents
        utility(h)      Highest welfare index for household type h;

equations udef, housing, number, mdef;

udef(h,r)..     u(h,r)**rho(h) =e= alpha(h) * g(r)**rho(h) +
                                (1-alpha(h)) * (y(h)/p(r)**beta)**rho(h);

housing(r)..    p(r) * k(r) =e= sum(h, m(h,r) * y(h) * beta);

mdef(h,r)..     utility(h) =g= u(h,r);

number(h)..     n(h) =e= sum(r, m(h,r));

*       Define the complementarity relationship (complementary
*       slackness) for equations and variables:

model   tiebout / udef.u, mdef.m, number.utility, housing.p /;

*       Assign some initial values:

p.l(r)   = 1;
m.l(h,r) = 0;
utility.l(h) = 1;

u.l(h,r) = (alpha(h) * g(r)**rho(h) +
                                (1-alpha(h)) * (y(h)/p.l(r)**beta)**rho(h))**(1/rho(h));
*       Solve for the initial equilibrium:

solve tiebout using mcp;
$if %run% == 1 $exit

display u.l, m.l;

parameter       bmkequil        Summary of benchmark equilibrium
                demograph       Household characterstics;

bmkequil(h,"utility",r) = u.l(h,r);
bmkequil(h,"utility","level") = utility.l(h);

demograph("alpha",h) = alpha(h);
demograph("sigma",h) = sigma(h);
demograph("number",h) = n(h);

bmkequil(h,"number",r) = m.l(h,r);

bmkequil("capital","supply",r) = k(r);
bmkequil("capital","price",r) = p.l(r);

bmkequil("G","supply",r) = g(r);

parameter       g0      Benchmark provision of public goods;
g0(r) = g(r);

*       Perform a variation in public provision:

g(r) = g(r) * uniform(0.5, 1.5);

solve tiebout using mcp;

*       Report changes in household welfare and location:

parameter       delta           Changes induced by revised allocation of
public goods
                newequil        Summary of new equilibrium;

delta(h,"EV") = 100 * (utility.l(h) / bmkequil(h,"utility","level") - 1);
delta(h,r) = 100 * (m.l(h,r) - bmkequil(h,"number",r))/n(h);
delta("G",r) = 100 * (g(r)/g0(r) - 1);
delta("P",r) = 100 * (p.l(r) / bmkequil("capital","price",r) - 1);

newequil(h,"utility",r) = u.l(h,r);
newequil(h,"utility","level") = utility.l(h);

demograph("alpha",h) = alpha(h);
demograph("sigma",h) = sigma(h);
demograph("number",h) = n(h);

newequil(h,"number",r) = m.l(h,r);

newequil("capital","supply",r) = k(r);
newequil("capital","price",r) = p.l(r);

newequil("G","supply",r) = g(r);

display bmkequil, newequil, demograph,  delta;
