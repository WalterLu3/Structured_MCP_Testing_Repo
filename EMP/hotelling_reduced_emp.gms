*! title: Hotelling Model of Optimal Resource Extraction over an Infinite Horizon
*! source: MCPLIB, hotelling/huber/hotellingEMP
*! reference: Thomas Rutherford, a model sent to Michael Ferris and Steve Dirkse on 25 March 2010 and Olivier Huber (the message is quoted below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: AVI
*! tags: fixed-vars
* Testing repository version of mcplib2/hotelling/huber/hotellingEMP.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Thomas Rutherford, a model sent to Michael Ferris and Steve Dirkse on 25 March 2010 and Olivier Huber (the message is quoted below).
* Olivier Huber's reduced formulation (April 2023) of the Hotelling NLP of hotelling.gms
* (mcplib2/public): CX and CA are eliminated, and their definitions become the constraints
* cxdef_red and cadef_red. Its KKT conditions are formed by EMP.
* The EMP information is written in ReSHOP syntax (embeddedCode reshop) in place of the MCPLIB
* file's EMP info file; option emp = reshop is needed for that syntax. The single agent is
* placed in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP, as JAMS does
* for the MCPLIB file's 'equilibrium' with one 'min' agent.
* Only the first solve of the MCPLIB file is kept. The file goes on to solve the reduced
* model as an NLP, then the full formulation (hotelling_emp) from LP iterations; those parts
* are removed, as are the PATHVI and JAMS option files it writes.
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

EX.l(tp) = 2; RA.l(tp) = 44;
* OH: Note that these are completly wrong. cxdef and cadef trivially gives 1 as upper bound ...
CX.l(pp) = 5023; CA.l(pp) = 100;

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
MODEL Hotelling /objdef, cxdef, cadef, rscav, rsvav, rdflim, prvlim/;

* Start of the reduced formulation
$macro CXred(xx)   (1 - (URSC(xx) + PRSV(xx)) /(ursc0 + prsv0))
$macro CAred(xx)   (1 - URSC(xx) /ursc0)

EQUATIONS       objdef_red, cxdef_red, cadef_red;

*        Objective equation in reduced form
objdef_red.. 
		PVEX =e= -sum(tp, pv(tp)* (px * EX(tp)
		-  EX(tp) * (xcst0 + (xcst_u-xcst0)*CXred(tp))
		-  RA(tp) * (acst0 + (acst_u-acst0)*CAred(tp))));


*       Cumulative extraction:

cxdef_red(pp)..	
        0 =L= CXred(pp);

*       Cumulative reserve additions:

cadef_red(pp)..             0 =L= CAred(pp);

MODEL Hotelling_red /objdef_red, cxdef_red, cadef_red, rscav, rsvav, rdflim, prvlim/;

embeddedCode reshop:
opt: min PVEX EX RA PRSV URSC objdef_red cxdef_red cadef_red rscav rsvav rdflim prvlim
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;

solve Hotelling_red using emp;
