*! title: Shoven and Whalley's 2x2x2 general equilibrium example with a capital tax
*! source: MCPLIB, jel
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of jel.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The two solves are instances: the reference case, and the tax case started from it.
* Instances, selected with --run (default 1):
*   run=1  reference case
*   run=2  50% tax on capital in MFRS
$if not set run $set run 1
$ifE (%run%<1)or(%run%>2) $abort --run must be between 1 and 2
*==>JEL.GMS             GAMS/MCP FORMULATION OF 2x2x2 EXAMPLE.

OPTION SYSOUT=ON;

$TITLE: JEL/CGE

*  Reference:  Shoven and Whalley: "Applied G.E. Models"
*              Journal of Economic Literature, XXII (1984)
*

SETS
        F  FACTORS    /LABOR, CAPITAL/
        S  SECTORS    /MFRS,  NONMFRS/
        H  HOUSEHOLDS /RICH,  POOR/;

ALIAS (H,K), (S,SS), (F,FF);
*
*       DEMAND FUNCTION PARAMETERS.
*
PARAMETER SIGMAC(H)
       / RICH    1.5 ,  POOR    0.75/;

TABLE ALPHA(S,H)
                RICH    POOR
        MFRS    0.5     0.3     
        NONMFRS 0.5     0.7;

TABLE E(F,H)
                RICH    POOR
        LABOR             60
        CAPITAL   25
*
*       PRODUCTION FUNCTION PARAMETERS.
*
PARAMETER PHI(S)
        / MFRS 1.5,  NONMFRS 2.0 /;

TABLE DELTA(F,S)
                        MFRS    NONMFRS         
        LABOR           0.6     0.7
        CAPITAL         0.4     0.3;

PARAMETER SIGMA(S)
      /  MFRS 2.0,   NONMFRS 0.5/;

PARAMETER       TSHR(H) Share of tax revenue /RICH 0.4, POOR 0.6/,
                T(F,S)  Ad-valorem tax rates;

T(F,S) = 0;

POSITIVE
VARIABLES
        W(F)            FACTOR PRICE,
        P(S)            COMMODITY PRICE,
        Y(S)            PRODUCTION LEVEL,
        I(H)            INCOME;

EQUATIONS
        FMKT(F)         FACTOR MARKET,
        CMKT(S)         COMMODITY MARKET,
        PROFIT(S)       ZERO PROFIT,
        INCOME(H)       INCOME EQUATION;

FMKT(F)..       SUM(H, E(F,H)) =G= 
                SUM(S, Y(S) * PHI(S)**(SIGMA(S)-1) * 
                (DELTA(F,S) * (SUM(FF, DELTA(FF,S)**SIGMA(S) * 
                (W(FF)*(1 + T(FF,S)))**(1 - SIGMA(S)))
                **(1/(1-SIGMA(S)))/PHI(S))
                / (W(F) * (1 + T(F,S))))**SIGMA(S));

CMKT(S)..       Y(S) =G= SUM(H, 
                (I(H)/SUM(SS, ALPHA(SS,H) * P(SS)**(1-SIGMAC(H)))) *
                ALPHA(S,H) * (1 /P(S))**SIGMAC(H));

PROFIT(S)..     SUM(F, DELTA(F,S)**SIGMA(S) * 
                (W(F)*(1 + T(F,S)))**(1 - SIGMA(S)))**(1/(1-SIGMA(S)))/PHI(S)
                =G= P(S);

INCOME(H)..     I(H) =G= SUM(F, E(F,H) * W(F)) + TSHR(H) * 
                SUM((S,F), T(F,S) * W(F) * Y(S) * PHI(S)**(SIGMA(S)-1) * 
                (DELTA(F,S) * (SUM(FF, DELTA(FF,S)**SIGMA(S) * 
                (W(FF)*(1 + T(FF,S)))**(1 - SIGMA(S)))
                **(1/(1-SIGMA(S)))/PHI(S))/(W(F) * (1 + T(F,S))))**SIGMA(S));

MODEL JEL / FMKT.W, CMKT.P, PROFIT.Y, INCOME.I/;

*       COMPUTE SOLUTION FOR THIS DIMENSION PROBLEM:

W.LO(F) = 0.0001;
P.LO(S) = 0.0001;

W.L(F) = 1;
P.L(S) = 1;
Y.L(S) = 10;
I.L(H) = SUM(F, W.L(F) * E(F,H));

*       SOLVE THE REFERENCE CASE:

I.FX(H) = I.L(H);
SOLVE JEL USING MCP;
$if %run% == 1 $exit

*       APPLY TAX IN TEST PROBLEM:

T("CAPITAL","MFRS") = 0.5;
SOLVE JEL USING MCP;
