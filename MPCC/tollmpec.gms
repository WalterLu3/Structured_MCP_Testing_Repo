*! title: Traffic Equilibrium - Mpec Formulation
*! source: MPECLib (GAMS World), tollmpec
* Testing repository version of misc2/tollmpec.gms, misc2/siouxfls.dat from MPECLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence).
* MPECLib instance: tollmpec.
* References (MPECLib):
*   Dirkse, S P, and Ferris, M C, MCPLIB: A Collection of Nonlinear Mixed Complementarity
*     Problems. Optimization Methods and Software 5 (1995), 319-345.
*   Dirkse, S P, and Ferris, M C, Traffic Modeling and Variational Inequalities Using GAMS. In
*     Toint, P L, Ed, Operations Research and Decision Aid Methodologies in Traffic and
*     Transportation Management. Springer Verlag, 1997.
* siouxfls.dat (the Sioux Falls network) is folded in. Commented out: the option file and
* iteration limit of the MCP TRAFFIC (which the file does not solve) and the options
* integer4, integer5, real4, real5 (settings of an old MPEC solver).
$TITLE TRAFFIC EQUILIBRIUM - MPEC FORMULATION
$inlinecom /* */

SCALARS
  profitmpec,
  profitmcp,
  RHO	/ 0.3 /;

SET     N NODES /1*24/;

ALIAS (I,N), (J,N), (K,N), (L,N);

SET     DEST(J)		IDENTIFICATION OF DESTINATION NODES,
	ACTIVE(I,J,K)	IDENTIFIES THE SET OF ACTIVE ARCS,
        A(N,N)		ARCS,
	err(N,N)	error checking,
        tolled(N,N)	tolled arcs;

* --- begin siouxfls.dat (folded in from the MPECLib include file)
SET PARAM /A, B, K/

TABLE ARC_COST(I,J,PARAM)  Arc cost data
            A           B        K
1.2         6           90      25.9002
2.6         5           75      4.9582
3.12        4           60      23.4035
4.11        6           90      4.9088
5.9         5           75      10
7.8         3           45      7.8418
8.9        10           150     5.0502
9.10        3           45      13.9158
10.15       6           90      13.5120
10.17       8           120     4.9935
11.14       4           60      4.8765
13.24       4           60      5.0913
14.23       4           60      4.9248
15.22       4           60      10.3150
16.18       3           45      19.6799
18.20       4           60      23.4035
20.21       6           90       5.0599
21.22       2           30      5.2299
22.23       4           60      5.0000
1.3         4           60      23.4035
3.4         4           60      17.1105
4.5         2           30      17.7828
5.6         4           60      4.9480
6.8         2           30      4.8986
7.18        2           30      23.4035
8.16        5           75      5.0458
10.11       5           75      10.00
10.16       5           75      5.1335
11.12       6           90      4.9088
12.13       3           45      25.9002
14.15       5           75      5.1275
15.19       4           60      15.6508
16.17       2           30      5.2299
17.19       2           30      4.8240
19.20       4           60      5.0026
20.22       5           75      5.0757
21.24       3           45      4.8854
23.24       2           30      5.0785;

ARC_COST(I,J,PARAM)$ARC_COST(J,I,PARAM) = ARC_COST(J,I,PARAM);
ARC_COST(I,J,"A") = ARC_COST(I,J,"A");
ARC_COST(I,J,"B") = ARC_COST(I,J,"B") / 100;
OPTION ARC_COST:4;
DISPLAY ARC_COST;

PARAMETER COEF_A(I,J), COEF_B(I,J), COEF_K(I,J);
COEF_A(I,J) = ARC_COST(I,J,"A");
COEF_B(I,J) = ARC_COST(I,J,"B");
COEF_K(I,J) = ARC_COST(I,J,"K");

TABLE D0(I,J)  Trip matrix
  1  2  3  4  5  6  7  8  9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24
1 0  1  1  5  2  3  5  8  5 13  5  2  5  3  5  5  4  1  3  3  1  4  3  1
2    0  1  2  1  4  2  4  2  6  2  1  3  1  1  4  2  0  1  1  0  1  0  0
3       0  2  1  3  1  2  1  3  3  2  1  1  1  2  1  0  0  0  0  1  1  0
4          0  5  4  4  7  7 12 14  6  6  5  5  8  5  1  2  3  2  4  5  2
5             0  2  2  5  8 10  5  2  2  1  2  5  2  0  1  1  1  2  1  0
6                0  4  8  4  8  4  2  2  1  2  9  5  1  2  3  1  2  1  1
7                   0 10  6 19  5  7  4  2  5 14 10  2  4  5  2  5  2  1
8                      0  8 16  8  6  6  4  6 22 14  3  7  9  4  5  3  2
9                         0 28 14  6  6  6  9 14  9  2  4  6  3  7  5  2
10                           0 40 20 19 21 40 44 39  7 18 25 12 26 18  8
11                              0 14 10 16 14 14 10  1  4  6  4 11 13  6
12                                 0 13  7  7  7  6  2  3  4  3  7  7  5
13                                    0  6  7  6  5  1  3  6  6 13  8  8
14                                       0 13  7  7  1  3  5  4 12 11  4
15                                          0 12 15  2  8 11  8 26 10  4
16                                             0 28  5 13 16  6 12  5  3
17                                                0  6 17 17  6 17  6  3
18                                                   0  3  4  1  3  1  0
19                                                      0 12  4 12  3  1
20                                                         0 12 24  7  4
21                                                            0 18  7  5
22                                                               0 21 11
23                                                                  0  7;

D0(I,J)$D0(J,I) = D0(J,I);
D0(I,J) = D0(I,J) * 0.11;
OPTION D0:2;
DISPLAY D0;

*       Identify arcs using flow cost parameter:

A(I,J) = YES$COEF_A(I,J);

*       Identify destination nodes using the trip table:

DEST(J) = YES$SUM(I, D0(I,J));
* --- end siouxfls.dat

ACTIVE(A,K) = YES$DEST(K);
ACTIVE(I,J,I) = NO;
ACTIVE(I,I,J) = NO;

TOLLED("4","5") = yes;
TOLLED("4","11") = yes;
TOLLED("10","15") = yes;

err(TOLLED) = not A(TOLLED);

abort$(card(err)) "Tolled arcs must be arcs!", err;

VARIABLES       X(I,J,K)        FLOW TO K ALONG ARC I-J,
                T(I,J)          TIME TO GET FROM NODE I TO NODE J,
                F(I,J)          AGGREGATE FLOW ON ARC I-J,
		trffcost(I,J)	tarriff on arc I-J;

EQUATION        RATIONAL(I,J,K)         COST MINIMIZATION
                BALANCE(I,J)            MATERIAL BALANCE
                FDEF(I,J)               AGGREGATE FLOW DEFINITION;

*       The following constraint imposes individual rationality.

*       The time to reach node K from node I is no greater than
*       the time required to travel from node I to node J and then
*       from node J to node K.

RATIONAL(I,J,K)$ACTIVE(I,J,K)..
	COEF_A(I,J) + COEF_B(I,J) * POWER(F(I,J)/COEF_K(I,J),4) + T(J,K)
        + 100 * trffcost(I,J)$tolled(I,J)
		=G= T(I,K);

*       The flow into a node equals demand plus flow out:

BALANCE(I,J)$T.UP(I,J)..
	SUM(K$ACTIVE(I,K,J),X(I,K,J)) =G=
	SUM(K$ACTIVE(K,I,J),X(K,I,J)) + D0(I,J);

*       Flow on a given arc constitutes flows to all destinations K:

FDEF(A)..
        F(A) =E= SUM(K$ACTIVE(A,K), X(A,K));

*       Here is the MCP model:

MODEL TRAFFIC / RATIONAL.X, BALANCE.T, FDEF.F /;

*       Initial levels for arc flows are needed so that we can
*       properly evaluate the nonlinear functions:

F.L(A) = COEF_K(A);
X.L(A,K) = 0.0;
T.L(I,J)   = COEF_A(I,J)$A(I,J) + SMIN(K$A(I,K),COEF_A(I,K))$(NOT A(I,J));

*       Lower bounds are zero for flows, positive for times:

X.LO(A,K) = 0.0;
T.LO(I,J)   = 0.0;

*       Fixing values causes corresponding equilibrium conditions
*       to be dropped, or makes the model OK as an MCP if there is
*       no corresponding equilibrium condition.

T.FX(I,I) = 0;
F.FX(I,J)$(NOT A(I,J)) = 0;
trffcost.fx(tolled(I,J)) = 0.0;
traffic.holdfixed = 1;
* [testing repository: commented out, a solver selection or option file]
* traffic.optfile = 1;

* [testing repository: commented out, a solver limit]
* TRAFFIC.ITERLIM = 8000;
* SOLVE TRAFFIC USING MCP;

profitmcp = sum(ACTIVE(tolled(I,J),K), trffcost.l(I,J) * F.l(I,J));
display profitmcp;


* ++++++++ begin MPEC stuff +++++++++++++++++++++++

variable nprofit;
equation profitdef;

* why the constant? Bundle is _very_ sensitive to scaling!
profitdef .. nprofit =e= (-1) * (.1) * sum( ACTIVE(tolled(I,J),K),
                               trffcost(I,J) * F(I,J) );

MODEL MTRAFFIC / RATIONAL.X, BALANCE.T, FDEF.F,
                 profitdef /;

x.l(ACTIVE(tolled(I,J),K)) = x.l(I,J,K) + .001;

trffcost.lo( '4', '5') = .38;
trffcost.up( '4', '5') = .45;

trffcost.lo( '4','11') = .50;
trffcost.up( '4','11') = .55;

trffcost.lo('10','15') = .34;
trffcost.up('10','15') = .38;

trffcost.l(tolled(I,J)) = (trffcost.up(I,J) + trffcost.lo(I,J)) / 2;

* [testing repository: commented out, a solver selection or option file]
* option integer4 = 1500;	/* set maximum compfg call limit */
* option integer5 = 400;	/* set maximum iteration limit */
* option real4 = 5.0e-4;	/* set convgence tolerance */
* option real5 = 22;	/* set fmin to -real5 */
* 			/* bug in GAMS requires realX >= 0 */

mtraffic.holdfixed = 1;
solve mtraffic using mpec minimizing nprofit;
