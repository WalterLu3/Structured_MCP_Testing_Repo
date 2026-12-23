*! title: Simple Exchange Model Solved Via Iterative Surplus Minimization
*! source: MCPLIB, simple-ex
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of simple-ex.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Unchanged apart from this header.
$TITLE   SIMPLE EXCHANGE MODEL SOLVED VIA ITERATIVE SURPLUS MINIMIZATION

SET     I  CONSUMERS  /H1*H4/
        J  COMMODITIES /I1*I10/;

PARAMETER       SIGMA(I)        ELASTICITY OF SUBSTITUTION IN DEMAND
                THETA(J,I)      DEMAND SHARE PARAMETER
                OMEGA(J,I)      INITIAL ENDOWMENTS;

OPTION SEED = 10001;
THETA(J,I) = ROUND( UNIFORM(0,1), 1);
OMEGA(J,I) = UNIFORM(0,2);
SIGMA(I) = UNIFORM(0.5, 2);

VARIABLES       INC(I)  CONSUMER INCOME
                MU(I)   UNIT EXPENDITURE
                P(J)    PRICES;

EQUATIONS       INCDEF(I)       INCOME DEFINITION
                MKT(J)          MARKET CLEARANCE CONDITION
                MUDEF(I)        DEFINES UNIT EXPENDITURE;

MUDEF(I)..      MU(I) =E= SUM(J, THETA(J,I) * 
                                 P(J)**(1-SIGMA(I)))**(1/(1-SIGMA(I)));

INCDEF(I)..     INC(I) =E= SUM(J, P(J) * OMEGA(J,I));

MKT(J)..        SUM(I, OMEGA(J,I)) =E= 
                SUM(I, THETA(J,I) * (INC(I)/MU(I)) * (MU(I)/P(J))**SIGMA(I));

MODEL MODEL_MCP /MUDEF.MU, INCDEF.INC, MKT.P/;


MU.LO(I) = 5.0E-5;
P.LO(J) = 5.0E-5$SMAX(I, OMEGA(J,I));

*       Scale budget shares to sum to unity:

ALIAS (J,JJ);
THETA(J,I) = THETA(J,I) / SUM(JJ, THETA(JJ,I));

*       Initial starting point in the center of the simplex:

MU.L(I) = 1;
P.L(J) = 1 / CARD(J);

P.FX("I1") = 1;


SOLVE MODEL_MCP USING MCP;
