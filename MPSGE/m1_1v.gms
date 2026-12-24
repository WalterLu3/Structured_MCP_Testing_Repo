*! title: Model M1_1V: Closed 2x2 Economy -- Introduces Vector Syntax
*! source: MCPLIB, markusen/m1_1v
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_1v.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The solves are instances: the file runs as in MCPLIB up to the selected solve, earlier
* solves included (they give it its starting point), and stops after it.
* The benchmark check (a solve with iterlim = 0) is commented out.
* The solves of the algebraic version of the model (checks with iterlim = 0) are commented
* out.
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  counterfactual 1
*   run=2  counterfactual 2
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
scalar instance_ 'solves done (testing repository: --run selects the instance)' /0/;
$TITLE  Model M1_1V: Closed 2x2 Economy --  Introduces Vector Syntax
$ontext

November, 1995 (revised)


In this program, the scalar model, M1_1S, is interepreted as a
general model using GAMS sets and the MPSGE vector syntax.

$offtext

TABLE BENCH(*,*)  Benchmark financial flows (e.g. an input-output table)

                X       Y        W           CONS
        X     100             -100    
        Y             100     -100    
        W                      200           -200
        L     -40     -60                     100
        K     -60     -40                     100;

*       Declare the underlying sets:

SET     I   Produced goods          /X, Y/,
        F   Factors of production   /L, K/;

*     Use I and J to both index goods:

ALIAS (I,J), (F,FF);

PARAMETER       Y0(I)         Benchmark sectoral output,
                FD0(F,I)      Benchmark factor demands,
                C0(I)         Benchmark consumption demand, 
                E(F)          Factor endowments, 
                T(I)            Sectoral ad-valorem tax rate, 
                W0            Benchmark total consumption;

*       Extract data from the original format into model-specific arrays:

Y0(I)         = BENCH(I,I);          
FD0(F,I)      = -BENCH(F,I);
C0(I)         = -BENCH(I,"W");       
W0            = SUM(I, C0(I));
E(F)          = BENCH(F,"CONS");     
T(I)          = 0;

DISPLAY Y0, FD0, C0, E, T;

*       MPSGE model declaration follows:

$ONTEXT

$MODEL:M1_1V

*     Here we define production activities over the set I:

$SECTORS:
        Y(I)            ! Commodity production index
        W               ! Welfare index

$COMMODITIES:
        PW              ! Utility price index
        PC(I)           ! Commodity price index
        PF(F)           ! Factor price index

$CONSUMERS:
        CONS            ! Representative consumer


$PROD:Y(I) s:1
        O:PC(I)         Q:Y0(I)
        I:PF(F)         Q:FD0(F,I)   A:CONS  T:T(I)

$PROD:W  s:1
        O:PW            Q:W0
        I:PC(I)         Q:C0(I)

$DEMAND:CONS
        D:PW            Q:W0
        E:PF(F)         Q:E(F)

$OFFTEXT
$SYSINCLUDE mpsgeset M1_1V

*       Check the calibration:

* [testing repository: commented out, a check of the benchmark or a solution]
* M1_1V.ITERLIM = 0;
* $INCLUDE M1_1V.GEN
* SOLVE M1_1V USING MCP;
* M1_1V.ITERLIM = 2000;

*       Use labor as the numeraire commodity:

PF.FX("L") = 1;

*       Declare a GAMS parameter to hold the solution values:

PARAMETER REPORT        Summary report;

*       Extract solution values into this parameter:

REPORT("WELFARE"," ","BENCH") = W.L;    
REPORT("PRICE",I,"BENCH")     = PC.L(I);
REPORT("PRICE",F,"BENCH")     = PF.L(F);
REPORT("OUTPUT",I,"BENCH")    = Y.L(I);

*       Solve some counterfactuals: 50% tax on inputs to X production:

T("X") = 0.5;
$INCLUDE M1_1V.GEN

SOLVE M1_1V USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

REPORT("WELFARE"," ","50%TAX") = W.L;   
REPORT("PRICE",I,"50%TAX")     = PC.L(I);
REPORT("PRICE",F,"50%TAX")     = PF.L(F);   
REPORT("OUTPUT",I,"50%TAX")    = Y.L(I);

*       100% increase in labor Ement, tax set back to zero:

E("L") = 2 * E("L");    
T(I) = 0;

$INCLUDE M1_1V.GEN
SOLVE M1_1V USING MCP;
instance_ = instance_ + 1; abort.noError$(instance_ = %run%) 'instance %run% solved';

REPORT("WELFARE"," ","100%L") = W.L;
REPORT("PRICE",I,"100%L")     = PC.L(I);
REPORT("PRICE",F,"100%L")     = PF.L(F);
REPORT("OUTPUT",I,"100%L")    = Y.L(I);

*       Place all the output at the bottom of the listing file:

DISPLAY REPORT;

*     Present the algebraic syntax for the sake of completeness:

PARAMETER   ALPHA(F,I)  Factor input benchmark value share
            BETA(I)           Consumption value share;

ALPHA(F,I) = FD0(F,I) / SUM(FF, FD0(FF,I));
BETA(I) = C0(I) / W0;

EQUATIONS
      PROFIT(I)   Zero profit condition 
      CMKT(I)           Commodity market clearance
      FMKT(F)           Factor market clearance
      PRF_W       Zero profit for aggregate consumption
      MKT_W       Market clearance for aggregate consumption
      I_CONS            Income = factor earnings plus taxes;

PROFIT(I)..    (1+T(I)) * PROD(F, PF(F)**ALPHA(F,I)) =E= PC(I);

PRF_W..         PROD(I, PC(I)**BETA(I)) =E= PW;

CMKT(I)..   Y0(I) * Y(I) =E= C0(I) * W * PROD(J, PC(J)**BETA(J)) / PC(I);

MKT_W..         W0 * W =E= CONS / PW;

FMKT(F)..   E(F) =E= SUM(I, FD0(F,I) * Y(I) 
                  * PROD(FF, PF(FF)**ALPHA(FF,I))) / PF(F);

I_CONS..        CONS =E= SUM(F, PF(F) * E(F)) + SUM(I, T(I) * Y0(I) * Y(I) * 
                        PROD(F, PF(F)**ALPHA(F,I)) );

MODEL ALGEBRAIC /PROFIT.Y, PRF_W.W, CMKT.PC, FMKT.PF, MKT_W.PW, I_CONS.CONS/;
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;
