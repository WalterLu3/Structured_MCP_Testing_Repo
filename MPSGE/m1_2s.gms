*! title: Model M1_2S: Closed 2X2 Economy with Intermediate Inputs and Nesting
*! source: MCPLIB, markusen/m1_2s
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of markusen/m1_2s.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: James R. Markusen's MPSGE teaching models (General-Equilibrium Modeling using GAMS and MPSGE: Some Basics), as in MCPLIB.
* The benchmark check (a solve with iterlim = 0) is commented out.
* The solves of the algebraic version of the model (checks with iterlim = 0) are commented
* out.
* Solver limits and option files are commented out.
$TITLE  Model M1_2S: Closed 2X2 Economy with Intermediate Inputs and Nesting
$ontext

November, 1995 (revised)


                 Production Sectors          Consumers
   Markets  |    X       Y        W    |       CONS
   ------------------------------------------------------
       PX   |  120     -20     -100    |
       PY   |  -20     120     -100    |
       PW   |                   200    |       -200
       PL   |  -40     -60             |        100
       PK   |  -60     -40             |        100
    ------------------------------------------------------
 
$offtext

SCALAR  TX      Ad-valorem tax rate for X sector inputs /0/;

$ONTEXT

$MODEL: M1_2S

$SECTORS:
        X       ! Activity level for sector X
        Y       ! Activity level for sector Y
        W       ! Activity level for sector W (Hicksian welfare index)

$COMMODITIES:
        PX      ! Price index for commodity X
        PY      ! Price index for commodity Y
        PL      ! Price index for primary factor L
        PK      ! Price index for primary factor K
        PW      ! Price index for welfare (expenditure function)

$CONSUMERS:
        CONS    ! Income level for consumer CONS

*       MPSGE is based on the use of composite CES functions.

*       The following production function is a two-level CES.
*       In the VA, L and K form a Cobb-Douglas aggregate.
*       In the top level, Y and VA(L,K) have an elasticity of 
*       substituion equal to 0.5

*       Syntax issues regarding aggregate labels:
*
*       (i)   Labels may have 1-4 characters.
*       (ii)  These names are not case sensitive ("va:" = "VA:").
*       (iii) Names s: and t: are reserved for top level input and
*               output (substitution and transformation) aggregates.

$PROD:X s:0.5  va:1
        O:PX  Q:120
        I:PY  Q: 20
        I:PL   Q:40  va: A:CONS  T:TX
        I:PK   Q:60  va: A:CONS  T:TX

$PROD:Y s:0.75  va:1
        O:PY   Q:120
        I:PX   Q: 20
        I:PL   Q: 60  va:
        I:PK   Q: 40  va:

$PROD:W s:1
        O:PW   Q:200
        I:PX   Q:100
        I:PY   Q:100

$DEMAND:CONS
        D:PW   Q:200
        E:PL   Q:100
        E:PK   Q:100

$OFFTEXT
$SYSINCLUDE mpsgeset M1_2S

*       Benchmark replication:

* [testing repository: commented out, a check of the benchmark or a solution]
*         M1_2S.ITERLIM = 0;
* $INCLUDE M1_2S.GEN
*         SOLVE M1_2S USING MCP;
*         M1_2S.ITERLIM = 2000;

*       Fix the wage rate as numeraire: 

        PL.FX = 1;

*       Counterfactual:  100% tax on X sector inputs:

        TX = 1.0;
$INCLUDE M1_2S.GEN
        SOLVE M1_2S USING MCP;

*       Algebraic representation -- note the complexity of two-
*       level CES functions which are automatically generated within
*       MPSGE.


EQUATIONS
        PRF_X   Zero profit for sector X
        PRF_Y   Zero profit for sector Y
        PRF_W   Zero profit for sector W (Hicksian welfare index)

        MKT_X   Supply-demand balance for commodity X
        MKT_Y   Supply-demand balance for commodity Y
        MKT_L   Supply-demand balance for primary factor L
        MKT_K   Supply-demand balance for primary factor L
        MKT_W   Supply-demand balance for aggregate demand

        I_CONS  Income definition for CONS;

PRF_X.. 120 * ( 1/6 * PY**(1-0.5) +
                5/6 * (PL**0.4 * PK**0.6 * (1+TX))**(1-0.5) )**(1/(1-0.5))
                        =E= 120 * PX;

PRF_Y.. 120 * ( 1/6 * PX**(1-0.75) +
                5/6 * (PL**0.6 * PK**0.4)**(1-0.75) )**(1/(1-0.75))  
                        =E= 120 * PY;

PRF_W.. 200 * PX**0.5 * PY**0.5 =E= 200 * PW;

MKT_X.. 120 * X =E= 100 * W * PX**0.5 * PY**0.5 / PX + 20*Y*(PY/PX)**0.75;

MKT_Y.. 120 * Y =E= 100 * W * PX**0.5 * PY**0.5 / PY + 20*X*(PX/PY)**0.5;

MKT_W.. 200 * W =E= CONS / PW;

MKT_L.. 100  =E= 40 * X * (PX/((1+TX)*PL**0.4*PK**0.6))**0.5 
                                * PL**0.4 * PK**0.6 / PL +
                 60 * Y * (PY/(PL**0.6 * PK**0.4))**0.75
                                * PL**0.6 * PK**0.4 / PL;

MKT_K.. 100 =E=  60 * X * (PX/((1+TX)*PL**0.4*PK**0.6))**0.5 
                        * PL**0.4 * PK**0.6 / PK +
                 40 * Y * (PY/(PL**0.6 * PK**0.4))**0.75
                        * PL**0.6 * PK**0.4 / PK;

I_CONS.. CONS =E= 100*PL + 100*PK + 
                  TX * 100 * X * PL**0.4*PK**0.6 * 
                        (PX/((1+TX)*PL**0.4*PK**0.6))**0.5;

MODEL ALGEBRAIC /PRF_X.X, PRF_Y.Y, PRF_W.W, MKT_X.PX, MKT_Y.PY, MKT_L.PL, 
                 MKT_K.PK, MKT_W.PW, I_CONS.CONS /;

*       Check the benchmark:

        X.L=1; Y.L=1; W.L=1; PX.L=1; PY.L=1; PK.L=1; PW.L=1; CONS.L=200;

        TX = 0; 
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;

*       Solve the same counterfactual:

        TX = 1; 
* [testing repository: commented out, another formulation solved for comparison]
* SOLVE ALGEBRAIC USING MCP;
