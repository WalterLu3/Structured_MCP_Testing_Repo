*! title: An Mcp Formulation For Computing N Player Nash Equilibria
*! source: MCPLIB, games
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of games.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: GAME3 from van der Laan, Talman and van der Heyden (the first comment below).
* The loop over 25 random starting points (seed 1001) solves only the one selected by
* --run; the random numbers of the tests before it are still drawn, so each test starts
* where it did in MCPLIB. Solver statistics (time, iterations) and limits are commented out.
* Instances, selected with --run (default 1):
*   run=1  test TEST1: a random mixed strategy as starting point
*   run=2  test TEST2: a random mixed strategy as starting point
*   run=3  test TEST3: a random mixed strategy as starting point
*   run=4  test TEST4: a random mixed strategy as starting point
*   run=5  test TEST5: a random mixed strategy as starting point
*   run=6  test TEST6: a random mixed strategy as starting point
*   run=7  test TEST7: a random mixed strategy as starting point
*   run=8  test TEST8: a random mixed strategy as starting point
*   run=9  test TEST9: a random mixed strategy as starting point
*   run=10  test TEST10: a random mixed strategy as starting point
*   run=11  test TEST11: a random mixed strategy as starting point
*   run=12  test TEST12: a random mixed strategy as starting point
*   run=13  test TEST13: a random mixed strategy as starting point
*   run=14  test TEST14: a random mixed strategy as starting point
*   run=15  test TEST15: a random mixed strategy as starting point
*   run=16  test TEST16: a random mixed strategy as starting point
*   run=17  test TEST17: a random mixed strategy as starting point
*   run=18  test TEST18: a random mixed strategy as starting point
*   run=19  test TEST19: a random mixed strategy as starting point
*   run=20  test TEST20: a random mixed strategy as starting point
*   run=21  test TEST21: a random mixed strategy as starting point
*   run=22  test TEST22: a random mixed strategy as starting point
*   run=23  test TEST23: a random mixed strategy as starting point
*   run=24  test TEST24: a random mixed strategy as starting point
*   run=25  test TEST25: a random mixed strategy as starting point
$if not set run $set run 1
$ifE (%run%<1)or(%run%>25) $abort --run must be between 1 and 25
$TITLE  AN MCP FORMULATION FOR COMPUTING N PLAYER NASH EQUILIBRIA 

*       SET THE RANDOM NUMBER SEED SO THAT RUNS CAN BE REPRODUCED.

OPTION SEED = 1001;

OPTION SOLPRINT=OFF, LIMROW=0, LIMCOL=0;

SET     T               TESTS /TEST1*TEST25/,
        RUN(T)          TESTS TO RUN THIS TIME /TEST%run%/;

SCALAR  PEPS    /0/;

*       THE PROBLEM DATA:

*==>GAME3  FROM VAN DER LAAN, TALMAN AND VAN DER HEYDEN

SET     J               PLAYERS /J1*J4/,  
        I               STRATEGIES /I1*I2/,
        SS              STRATEGY PROFILES /S1*S1000/,
        S(SS)           ACTIVE STRATEGY PROFILES,
        LINK(SS,I,J)    CONNECTION BETWEEN ACTIONS AND PROFILES;

*       ORIGINAL DATA ACCIDENTALLY ERASED - BUT WE DO HAVE THE
*       "REDUCED FORM" PAYOFF STRUCTURE:

TABLE   PAYOFF(SS,J)    PAYOFF MATRIX
         J1      J2      J3      J4
S1       -3      -4      -1      -6
S2       -3      -6      -6      -3
S3       -4      -2      -3      -5
S4       -2      -4      -3      -1
S5       -3      -5      -3      -3
S6       -3      -3      -3      -2
S7       -4      -3      -3      -3
S8       -1      -6      -2      -2
S9       -4      -5      -2      -5
S10      -1      -2      -2      -2
S11      -4      -7      -6      -2
S12      -3      -4      -5      -4
S13      -1      -8      -4      -4
S14      -1      -6      -6      -7
S15      -6      -3      -1      -1
S16      -8      -5      -5      -5;

ALIAS (I,I1),(I,I2),(I,I3),(I,I4);
S("S1") = YES;
LOOP((I1,I2,I3,I4),
        LINK(S,I1,"J1") = YES;
        LINK(S,I2,"J2") = YES;
        LINK(S,I3,"J3") = YES;
        LINK(S,I4,"J4") = YES;
        S(SS)$S(SS-1) = YES;
        S(SS)$S(SS+1) = NO;
);
S(SS) = NO;
S(SS) = YES$SUM(J, ABS(PAYOFF(SS,J)));

set     COMMON(J,SS,SS) POINTER FOR COMPUTING PURE EQUILIBRIA;

PARAMETER 
        REPORT(I,J,*)   EQUILIBRIUM SUMMARY,
        SUMMARY(*,*)    SOLUTION SUMMARY
        DEV(SS)         DEVIATION INDEX FOR PURE STRATEGY EQUILIBRIUM;

SCALAR CHANGED          TEMPORARY FLAG FOR GENERATING LINK;

ALIAS (I,II), (J,JJ), (S,SP);

*       IF WE ARE COMPUTING PURE STRATEGY EQUILIBRIA, WE NEED TO 
*       IDENTIFY "ADJACENT" STRATEGY PROFILES:

COMMON(J,S,SP) = YES$SMAX(I, 1$(LINK(S,I,J)*LINK(SP,I,J)));

*       ---------------------------------------------------------------
*       DEFINE THE MCP FORMULATION HERE:

POSITIVE
VARIABLE        P(I,J)          PROBABILITY OF STRATEGY I BY PLAYER J, 
                Q(J)            SCALE PARAMETER FOR PLAYER J PROBABILITIES
                PI(J)           EXPECTED RETURN TO PLAYER J;

EQUATION        PIDEF(J)        EXPECTED PAYOFF DEFINITION, 
                SIMPLEX(J)      SIMPLEX CONSTRAINT
                EQUIL(I,J)      EXCESS RETURN FROM PURE STRATEGY;

*       VARIABLE X IS INTRODUCED ONLY TO SIMPLIFY ALGEBRA.  AT ANY
*       SOLUTION, Q(J)=1 AND X(I,J)=P(I,J).

*       EXPECTED PAYOFF:

PIDEF(J)..

        PI(J) =E= SUM(S, PAYOFF(S,J) * 
                PROD(JJ, SUM(I$LINK(S,I,JJ), P(I,JJ)/Q(JJ))));

*       PROBABILITIES SUM TO 1:

SIMPLEX(J)..    SUM(I, P(I,J)) =G= 1;

*       STRATEGY I BY PLAYER J MUST YIELD NO MORE THAN THE EXPECTED
*       RETURN:

EQUIL(I,J)..

        PI(J) =G= SUM(S$LINK(S,I,J),  PAYOFF(S,J) * 

          PROD(JJ$(ORD(JJ) NE ORD(J)), 
                SUM(II$LINK(S,II,JJ), P(II,JJ)/Q(JJ))));

MODEL NASH /PIDEF.PI, EQUIL.P, SIMPLEX.Q/;

*       REQUIRE 2 MEGABYTES OF MEMORY, AND SET AN UPPER BOUND OF 
*       8000 LEMKE PIVOTS:

* [testing repository: commented out, a solver limit]
* NASH.WORKSPACE = 2;
* NASH.ITERLIM = 8000;

SCALAR  NEQ     NUMBER OF DISTINCT EQUILIBRIA DETECTED /0/;

SET     EQ              SET OF EQUILIBRIA /EQ1*EQ200/
        E(EQ)           CURRENT EQUILIBRIUM;

PARAMETER  PROB(EQ,I,J) EQUILIBRIUM STRATEGIES;PROB(EQ,I,J) = 0;

*       FIND ALL THE PURE STRATEGY EQUILIBRIA:

DEV(S) = SMAX((J,SP)$SMIN(JJ$(ORD(JJ) NE ORD(J)), 
                1$COMMON(JJ,SP,S)), PAYOFF(SP,J) - PAYOFF(S,J));
LOOP(S$(DEV(S) LT 1.0E-6),
  NEQ = NEQ + 1;
  E(EQ) = YES$(ORD(EQ) EQ NEQ);
  PROB(E,I,J) = 1$LINK(S,I,J);
);
IF (NEQ GT 0, DISPLAY PROB;);


*       RUN A NUMBER OF IID TESTS TO EVALUATE ROBUSTNESS
*       OF THE FORMULATION:

LOOP(T,

* [testing repository: commented out, solver statistics]
*         SUMMARY(T,"STATUS") = 0;
*         SUMMARY(T,"RESUSD") = 0;
*         SUMMARY(T,"ITERS")  = 0;
*         SUMMARY(T,"DISTINCT")  = 0;

        Q.LO(J) = 0.01;
        Q.L(J)  = 1;
        P.L(I,J) = MAX(UNIFORM(0,1), PEPS);
        P.L(I,J) = P.L(I,J) / SUM(II, P.L(II,J));
        PI.L(J) = 1;
        IF (RUN(T),

*       FIRST SOLVE WITH LOWER BOUNDS:

          PI.LO(J) = -INF;
          P.LO(I,J) = PEPS;
          SOLVE NASH USING MCP;
* [testing repository: commented out, solver statistics]
*           SUMMARY(T,"RESUSD") = SUMMARY(T,"RESUSD") + NASH.RESUSD;
*           SUMMARY(T,"ITERS") = SUMMARY(T,"ITERS") + NASH.ITERUSD;
*           SUMMARY(T,"STATUS") = NASH.SOLVESTAT;

*       THEN SOLVE WITH ZERO BOUND:

          IF (PEPS,
            IF (SMIN((I,J), P.L(I,J)-P.LO(I,J)) EQ 0,
              P.LO(I,J) = 0;
              SOLVE NASH USING MCP;
* [testing repository: commented out, solver statistics]
*               SUMMARY(T,"RESUSD") = SUMMARY(T,"RESUSD") + NASH.RESUSD;
*               SUMMARY(T,"ITERS") = SUMMARY(T,"ITERS") + NASH.ITERUSD;
*               SUMMARY(T,"STATUS") = NASH.SOLVESTAT;
            );
          );

*       IF WE HAVE A SOLUTION, DETERMINE WHETHER IT IS DISTINCT:

          IF (NASH.SOLVESTAT EQ 1,
            IF (NEQ GT 1,
              E(EQ) = YES$(ORD(EQ) LE NEQ);
              IF (SMIN(E,SUM((I,J),ABS(P.L(I,J)-PROB(E,I,J)))) GT 1.0E-5,
                NEQ = NEQ + 1;
                E(EQ) = YES$(ORD(EQ) EQ NEQ);
                PROB(E,I,J) = P.L(I,J);
* [testing repository: commented out, solver statistics]
* 		SUMMARY(T,"DISTINCT") = NEQ;
              );
            );
          );
        );
);
* [testing repository: commented out, solver statistics]
* SUMMARY("AVERAGE","RESUSD") = SUM(T, SUMMARY(T,"RESUSD")) / CARD(T);
* SUMMARY("AVERAGE","ITERS")  = SUM(T, SUMMARY(T,"ITERS"))  / CARD(T);
* SUMMARY("AVERAGE","SOLVED") = SUM(T$(SUMMARY(T,"STATUS") EQ 1), 1) / CARD(T);
OPTION PROB:3:2:1;
DISPLAY NEQ, PROB;
