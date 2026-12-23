*! title: Hotelling Model of Optimal Resource Extraction over an Infinite Horizon
*! source: MCPLIB, public/hotelling
*! reference: Thomas Rutherford, a model sent to Michael Ferris and Steve Dirkse on 25 March 2010 (the message is quoted below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/hotelling.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Thomas Rutherford, a model sent to Michael Ferris and Steve Dirkse on 25 March 2010 (the message is quoted below).
* The NLP solve gives the MCP its starting point (its solution and multipliers, perturbed)
* and is kept. Commented out: the check that the MCP is solved at that point (iterlim = 0),
* the solver selection, option file and iteration limit.
* Option --horizon (default 2200, set in the MCPLIB file): the last year, from 2010.
* Email addresses in the quoted message are removed.
$ontext
From: Thomas Rutherford
Date: March 25, 2010 2:34:59 PM CDT
To: Michael Ferris, Steve Dirkse
Cc: Alex Meeraus
Subject: Problematic model

Here is a model which does not go well with PATH but solves reliably with CONOPT.  Are there switches which would make this work better?

I am really interested in solving it as an MCP so that I can embed the model into an equilibrium framework more easily.

$offtext

$title  Hotelling Model of Optimal Resource Extraction over an Infinite Horizon

$if not set horizon $set horizon 2200

set    tp     /2010*%horizon%/,
       pp(tp) / 2011*%horizon%/,
       tp0(tp) /2010/;

parameter
rdf     Upper bounds on resource depletion factors /0.03/,
prv     Upper bounds on production-reserve ratios /0.06/,
xcst0   Extraction cost coefficients - $ per GJ /2/
xcst_u  Upper bound extraction cost  /10/
acst0   Benchmark cost of reserve additions - $ per GJ /3/
acst_u  Cost of reserve additions - $ per GJ /10/,
ursc0   Benchmark undiscovered resources /1/,
prsv0   Benchmark proven reserves /2/,
px      Future value price of output,
pv(tp)  Present value prices;

pv(tp) = 1/(1.05**(ord(tp)-1));
px = 20;

VARIABLE
       PVEX            Present value of extraction;

NONNEGATIVE
VARIABLES
       EX(tp)          Extraction (production) of fossil fuels (EJ)
       RA(tp)          Reserve additions
       PRSV(tp)        Proven reserves
       URSC(tp)        Undiscovered resources
       CX(tp)          Cumulative production as fraction of total resource base
       CA(tp)          Cumulative reserve additions as a fraction of undiscovered resources;

EQUATIONS       objdef, cxdef, cadef, rscav, rsvav, rdflim, prvlim;

*       Present value profit equals the value of output less cost present 
*       value cost of extraction and reserve additions:

objdef.. 
		PVEX =e= -sum(tp, pv(tp)* (px * EX(tp)
		-  EX(tp) * (xcst0 + (xcst_u-xcst0)*CX(tp))
		-  RA(tp) * (acst0 + (acst_u-acst0)*CA(tp))));
*       Cumulative extraction:

cxdef(pp)..	

        CX(pp) =e= 1 - (URSC(pp) + PRSV(pp)) /(ursc0 + prsv0);

*       Cumulative reserve additions:

cadef(pp)..             CA(pp) =e= 1 - URSC(pp) /ursc0;

*       Undiscovered resources and proven reserves:

rscav(tp+1)..           URSC(tp) =e= RA(tp) + URSC(tp+1);

rsvav(tp+1)..           PRSV(tp) + RA(tp) =e= EX(tp) + PRSV(tp+1);

*       Upper bound on reserve additions as a fraction of undiscovered resources:

rdflim(tp)..            rdf * URSC(tp) =g= RA(tp);

*       Extraction is limited by proven reserves:

prvlim(tp)..            prv * PRSV(tp) =g= EX(tp);

CX.FX(tp0) = 0;
CA.FX(tp0)  = 0;
URSC.FX(tp0) = ursc0;
PRSV.FX(tp0) = prsv0;
model Hotelling /all/;

*	If we use PATH, the model fails:
*       option nlp=pathnlp;

* [testing repository: commented out, a solver selection or option file]
* option nlp=conopt;
solve Hotelling using nlp minimizing PVEX;

NONNEGATIVE
VARIABLES
		P_CX(pp)	Shadow price -- cumulative extraction,
		P_CA(pp)	Shadow price -- cumulative additions,
		P_RSC(tp)	Shadow price -- resources,
		P_RSV(tp)	Shadow price -- reserves,
		P_RDF(tp)	Shadow price -- reserve additions,
		P_PRV(tp)	Shadow price -- proven reserves;

EQUATIONS	foc_ex, foc_ra, foc_prsv, foc_ursc, foc_cx, foc_ca;

FOC_EX(tp)..	pv(tp) * (xcst0 + (xcst_u-xcst0)*CX(tp)) + P_PRV(tp) + P_RSV(tp+1) =g= pv(tp)*px;

FOC_RA(tp)..	pv(tp) * (acst0 + (acst_u-acst0)*CA(tp)) + P_RDF(tp) + P_RSC(tp+1) =g= P_RSV(tp+1);

FOC_PRSV(pp(tp))..	P_RSV(tp) =e= P_CX(pp)/(ursc0+prsv0) + prv*P_PRV(pp) + P_RSV(tp+1);

FOC_URSC(pp(tp))..	P_RSC(tp) =e= P_CX(pp)/(ursc0+prsv0) + rdf*P_RDF(pp) + P_RSC(tp+1) + P_CA(pp)/ursc0;

FOC_CX(pp(tp))..	pv(pp) * EX(pp) * (xcst_u-xcst0) =e= P_CX(pp);

FOC_CA(pp(tp))..	pv(pp) * RA(pp) * (acst_u-acst0) =e= P_CA(pp);

model HotellingMCP /cxdef.P_CX, cadef.P_CA, rscav.P_RSC, rsvav.P_RSV, rdflim.P_RDF, prvlim.P_PRV,
		    foc_ex.EX, foc_ra.RA, foc_prsv.PRSV, foc_ursc.URSC, foc_cx.CX, foc_ca.CA/;

P_CX.L(pp) = cxdef.M(pp);
P_CA.L(pp) = cadef.M(pp);
P_RSC.L(tp) = rscav.M(tp);
P_RSV.L(tp) = rsvav.M(tp);
P_RDF.L(tp) = rdflim.M(tp);
P_PRV.L(tp) = prvlim.M(tp);

*.P_RSV.FX(tp0) = 0;

* [testing repository: commented out, a check of the benchmark or a solution]
* HotellingMCP.iterlim = 0;
* solve HotellingMCP using MCP;
* abort$(HotellingMCP.modelstat>2) "MCP model does not calibrate.";
scalar lb /0.9/, ub/1.1/;

* EX.L(pp) = uniform(lb,ub) * EX.L(pp);
URSC.L(pp) = uniform(lb,ub) * URSC.L(pp);
* RA.L(pp) = uniform(lb,ub) * RA.L(pp);
PRSV.L(pp) = uniform(lb,ub) * PRSV.L(pp);
CX.L(pp) = uniform(lb,ub) * CX.L(pp);
CA.L(pp) = uniform(lb,ub) * CA.L(pp);
P_CX.L(pp) = uniform(lb,ub) * P_CX.L(pp);
P_CA.L(pp) = uniform(lb,ub) * P_CA.L(pp);
P_RSC.L(tp) = uniform(lb,ub) * P_RSC.L(tp);

P_PRV.L(pp) = uniform(lb,ub) * P_PRV.L(pp);
* P_RDF.L(pp) = uniform(lb,ub) * P_RDF.L(pp);
* P_RSV.L(tp) = uniform(lb,ub) * P_RSV.L(tp);

EX.L(pp) = P_CX.L(pp)/(pv(pp) * (xcst_u-xcst0));
RA.L(pp) = P_CA.L(pp)/(pv(pp) * (acst_u-acst0));
* CA.L(pp) = 1 - URSC.L(pp) /ursc0;
* CX.L(pp) = 1 - (URSC.L(pp) + PRSV.L(pp)) /(ursc0 + prsv0);

option sysout=on;
option limrow = 100;
* [testing repository: commented out, a solver limit]
* HotellingMCP.iterlim = 10000;
* [testing repository: commented out, a solver selection or option file]
* HotellingMCP.optfile=1;
solve HotellingMCP using MCP;
