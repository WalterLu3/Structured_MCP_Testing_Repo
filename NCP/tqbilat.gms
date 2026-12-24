*! title: Bilateral tariff-quotas in a spatial equilibrium model
*! source: MCPLIB, tqbilat
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of tqbilat.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The benchmark check (a solve with iterlim = 0) is commented out.
$title  Bilateral tariff-quotas in a spatial equilibrium model 

$ontext

I have one more question.  I am imports from various countries 
( bilateral trade )  and the quota is the same for all countries,
countires are facing the same quota.

------------------------------

I have a hard time incorporating the discete case of the quotas.  I
was thinking that you might have working in this area. I would
greatly appreciate it if you help me specifying the tariff-quotas in
a CGE model.

--------------------------

I'd be happy to help with this, but I want to know precisely how you
want the tariff-quota instrument to work.  Is it something like:
tariff rate t0 up to import quantity q0, tariff rate t1 up to
quantity q1, etc.  Most of these can be easily incorporated in an MCP
model, provided that the tariff rate schedule is monotone increasing.

--------------------------

Thanks for respond to my e-mail. I was out on a business trip.  The
problem is simple... but I still need help especially in MCP
formulation

Here is the problem:

        If domestic price < world price then imports=0;

        If domestic price > world price, imported quantity q0 and tariff rate
        t0 where domestic price =world price+t0 

        If import quantity q1 then domestic price = world price + t1; and t0<t1.  

        And as you responded the tariff rate is monotonic increasing
        and involves discrete choices.  


Please, help Thanks in advance 


--------------------------

For purposes of illustration, make the model very simple spatial
equilibrium.  Also for simplicity, assume a benchmark with no tariff
quotas and a counterfactual in which they are applied:

$offtext


set     r       regions /r1*r4/;

alias (r,rr);

parameter       s0(r)           Reference supply in region r
                d0(r)           Reference demand in region r
		x0(r,rr)	Refernece bilateral trade
		globalx		Global aggregate exports
		thetax(r)	Benchmark share of global exports
		thetam(r)	Benchmark share of global imports
                eta(r)          Elasticity of supply
                sigma(r)        Elasticity of demand in region r;

eta(r) = uniform(0.5,2);
sigma(r) = uniform(0.5,2);

s0(r) = uniform(0,1);
d0(r) = uniform(0,1);
d0(r) = d0(r) * sum(rr, s0(rr)) / sum(rr, d0(rr));

globalx = sum(r, max(0, s0(r)-d0(r)));
thetax(r) = max(0, s0(r)-d0(r)) / globalx;
thetam(r) = max(0, d0(r)-s0(r)) / globalx;
x0(r,rr) = thetax(r) * thetam(rr) * globalx;

* --------------------------

* Here are the data describing tariff quota rates and limits:

set             ql      Quota levels (break points) /ql_1*ql_3/;

table   tqdata(r,ql,*)  Tariff quota data: import levels and associated tariffs

        ql_1.q  ql_1.t  ql_2.q  ql_2.t  ql_3.q  ql_3.t  
r1      0.25    0.1     0.25    0.2     inf     1
r2      0.10    0.1     0.10    0.25    inf     0.5;


parameter       error(r,ql)     Identifies error in tarriff structure;

loop((r,ql)$(ord(ql) ne card(ql)),
        error(r,ql) = yes$(tqdata(r,ql,"t") gt tqdata(r,ql+1,"t"))
);
abort$card(error) "Tariff rates not increasing?", error, tqdata

*       An infinite quota implies no restriction on quantity imported;

parameter       qlvl(r,ql)      Quota level
                t(r,ql)         Tariff rate;

*       For benchmark assume no tariffs:

qlvl(r,ql) = inf;
t(r,ql) = 0;

* --------------------------
* Here is the model:

positive
variables       m(r,rr,ql)		Imports
                p(r)			Regional price
                qr(r,rr,ql)		Quota rent;

equations       profit_m(r,rr,ql)	Zero profit for imports
                market(r)		Domestic market
                quota(r,rr,ql)		Limits on imports by tariff class;

market(r)..		s0(r) * p(r)**eta(r) + sum((rr,ql), m(rr,r,ql)) =e= 

				d0(r) * p(r)**(-sigma(r)) + sum((rr,ql), m(r,rr,ql));

profit_m(r,rr,ql)$(not sameas(r,rr))..	

		p(r) * (1 + qr(r,rr,ql) + t(rr,ql)) =g= p(rr);

quota(r,rr,ql)$((qlvl(rr,ql) lt inf) and (not sameas(r,rr)))..	

		qlvl(rr,ql) =g= m(r,rr,ql);

model   tquota / market.p, profit_m.m, quota.qr/;

m.l(r,rr,"ql_1") = x0(r,rr);
p.l(r) = 1;

m.fx(r,r,ql) = 0;

* --------------------------

*       Fix quota rents to zero in the event that
*       there are no quota limits on imports:

qr.fx(r,rr,ql)$(qlvl(rr,ql) eq inf) = 0;

* [testing repository: commented out, a check of the benchmark or a solution]
* tquota.iterlim = 0;
* solve tquota using mcp;
* tquota.iterlim = 2000;

* --------------------------

*	Assign restrictive quotas based on benchmark flows:

qlvl(r,ql)$sum(rr, x0(rr,r)) = 0.1 * sum(rr, x0(rr,r));
t(r,ql) = tqdata(r,ql,"t");

*       "Unfix" qr to solve the next model:

qr.up(r,rr,ql) = inf;
qr.fx(r,rr,ql)$(qlvl(rr,ql) eq inf) = 0;
qr.fx(r,r,ql) = 0;

solve tquota using mcp;
