*! title: Hotelling Model of Optimal Resource Extraction over an Infinite Horizon
*! source: MCPLIB, hotelling/hotellingEMP
*! reference: Thomas Rutherford, a model sent to Michael Ferris and Steve Dirkse on 25 March 2010 (the message is quoted below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: AVI
*! tags: fixed-vars
* Testing repository version of mcplib2/hotelling/hotellingEMP.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Thomas Rutherford, a model sent to Michael Ferris and Steve Dirkse on 25 March 2010 (the message is quoted below).
* The NLP of hotelling.gms (mcplib2/public), with its KKT conditions formed by EMP.
* The EMP information is written in ReSHOP syntax (embeddedCode reshop) in place of the MCPLIB
* file's EMP info file; option emp = reshop is needed for that syntax. The single agent is
* placed in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP, as JAMS does
* for the MCPLIB file's 'equilibrium' with one 'min' agent.
* Run 1 starts, as in MCPLIB, from five proximal steps (QCP solves on a linearized objective);
* run 2 starts from the levels set in the file, without those steps.
* Commented out: solver selections and the iteration limit.
* Option --horizon (default 2200, set in the MCPLIB file): the last year, from 2010.
* Email addresses in the quoted message are removed.
* Instances, selected with --run (default 1):
*   run=1  from five proximal QCP steps (as in MCPLIB)
*   run=2  from the levels set in the file
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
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
model Hotelling /objdef, cxdef, cadef, rscav, rsvav, rdflim, prvlim/;

*	If we use PATH, the model fails:
*       option nlp=pathnlp;

* [testing repository: commented out, a solver selection or option file]
* option nlp=conopt;
* solve Hotelling using nlp minimizing PVEX;

equation objlpdef;

objlpdef.. 
		PVEX =e= -sum(tp, pv(tp)* (px * EX(tp)
		-  EX(tp) * (xcst0 + (xcst_u-xcst0)*CX.l(tp))
*		-  EX.l(tp) * (xcst0 + (xcst_u-xcst0)*CX(tp))
		-  RA(tp) * (acst0 + (acst_u-acst0)*CA.l(tp))
*		-  RA.l(tp) * (acst0 + (acst_u-acst0)*CA(tp))
		))
*		+ 1e-1*sum(tp, sqr(CX(tp)-CX.l(tp)) + sqr(CA(tp)-CA.l(tp)))
		+ 1e-2*sum(tp, sqr(EX(tp)-EX.l(tp)) + sqr(RA(tp)-RA.l(tp)))
*		+ 1e-1*sum(tp, sqr(PRSV(tp)-PRSV.l(tp)) + sqr(URSC(tp)-URSC.l(tp)))
		;

model HotellingLP /objlpdef, cxdef, cadef, rscav, rsvav, rdflim, prvlim/;

EX.l(tp) = 2; RA.l(tp) = 44;
CX.l(pp) = 5023; CA.l(pp) = 100;

* snopt does not get dual feas for prox=1e-0
* need barepcomp 1e-9 for cplex
* can use conopt4,ipopth,cplex,xpress,snopt for QCP
* fairly insensitive to prox term 1e-4 to 1e-0
* [testing repository: commented out, a solver selection or option file]
* option qcp=gurobi;
$ifThen %run% == 1
set pgiter / p1*p5 /;
loop(pgiter, 
  solve HotellingLP using QCP min PVEX;
);

scalar toler / 1e-7 /;
* rscav.m(tp)$(rscav.m(tp) lt toler) = eps;
rdflim.m(tp)$(rdflim.m(tp) lt toler) = 0;
* these appear negative
* cxdef.m(tp)$(cxdef.m(tp) lt toler) = eps;
* cadef.m(tp)$(cadef.m(tp) lt toler) = eps;
* PATH gets confused with small values of ra
ra.l(tp)$(ra.l(tp) lt toler) = 0;
$endIf

* option nlp=pathnlp
* solve Hotelling using NLP min PVEX;
* turn off crash and perturb for PATH
embeddedCode reshop:
opt: min PVEX EX RA PRSV URSC CX CA objdef cxdef cadef rscav rsvav rdflim prvlim
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;

* [testing repository: commented out, a solver limit]
* Hotelling.iterlim = 10000;
solve Hotelling using EMP;

