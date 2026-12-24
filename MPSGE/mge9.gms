*! title: CGE Model with nonrival consumption
*! source: MCPLIB, keyzer/mge9
*! reference: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of keyzer/mge9.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below).
* The MCPLIB file's solve statement lacks its semicolon, so GAMS read the next assignment as
* part of it and the file did not compile; the semicolon is added.
$ONTEXT
-----------------------------------------------------------------------------
AGE9: Nonrival consumption
By M.A. Keyzer
-----------------------------------------------------------------------------
The model describes an equilibrium with Lindahl pricing of a single
non-rival good (TV) (see Definition 9.1 in Ginsburgh & Keyzer (1997): 'The
structure of applied general equilibrium models'). Consumers share the cost
of the non-rival commodity in accordance with their marginal utility with
respect to that commodity.
-----------------------------------------------------------------------------
$OFFTEXT

*== Dollar control commands ==*
$TITLE CGE Model with nonrival consumption
* suppress some print
$OFFSYMXREF
$OFFDOLLAR
$INLINECOM { }

*== 1. Declare and initialize sets ==*

 SET IT     Consumer aggregates     / FARMERS, WORKERS, EMPLOYERS, NATIONAL /
     I(IT)  Consumers               / FARMERS, WORKERS, EMPLOYERS /

     KT     Commodity aggregates    / FOOD, TEXTILE, LABOUR, EQUIPMENT, TV,
                                      TOTAL /
     K(KT)  Commodities             / FOOD, TEXTILE, LABOUR, EQUIPMENT, TV /
     RK(K)  Rival commodities       / FOOD, TEXTILE, LABOUR, EQUIPMENT /

     G(K)   Goods                   / FOOD, TEXTILE, TV /
     RG(G)  Rival goods             / FOOD, TEXTILE/
     NRG(G) Nonrival goods          / TV /

     F(K)   Factors                 / LABOUR, EQUIPMENT /
;
     ALIAS (G,GP);

*== 2. Parameters and Tables ==*

  PARAMETERS
      A0(K,G)      input output constants
      A1(G)        input output elasticities
      BETA0(I,K)   budget values
      BETA(I,K)    budget shares
      OMEGA(I,F)   endowments
      OMEGTOT(F)   total endowments
      PNORM        price norm
      SUMB(I)
;

 TABLE A0(K,G) Input output constants

                FOOD      TEXTILE      TV
 FOOD           .1         .2          0.
 TEXTILE        .1         .01        .01
 LABOUR         .5         .29        .4
 EQUIPMENT      .3         .5         .6
  ;

PARAMETER A1(G) Input output substitution elasticities

               / FOOD 2., TEXTILE .2, TV .6/
;

 TABLE BETA0(I,K) Budget values

                 FOOD       TEXTILE     TV       LABOUR   EQUIPMENT
 FARMERS         421        239         13       127        170
 WORKERS         532        128         22       178        160
 EMPLOYERS       263        137         21       179        220
  ;
* warning: these are not budget shares, there is a need for scaling
 SUMB(I) = SUM(K, BETA0(I,K));
 DISPLAY SUMB;
 BETA(I,K) = BETA0(I,K)/SUMB(I);

 TABLE OMEGA(I,F) Factor endowments

               LABOUR   EQUIPMENT
 FARMERS         10.0        30.0
 WORKERS         20.0        0.0
 EMPLOYERS       10.0        20.0
  ;

* Total endowments
  OMEGTOT(F) = SUM(I,OMEGA(I,F));

* Price norm
  PNORM = 100. ;

*== 3. Variables, equations and model definition ==*

$ONTEXT

$MODEL:MGE9

$SECTORS:
	Q(G)

$COMMODITIES:
	P(K)$RK(K)
	PHI(I,NRG)

$CONSUMERS:
	H(I)

$PROD:Q(G)  S:A1(G)  T:0
	O:P(G)$RG(G)		Q:1
	O:PHI(I,G)$NRG(G)	Q:1
	I:P(RK)			Q:A0(RK,G)

$REPORT:
	V:A(K,G)$RK(K)	I:P(K)	PROD:Q(G)

$DEMAND:H(I)  s:1
	E:P(F)		Q:OMEGA(I,F)
	D:P(RK)		Q:BETA(I,RK)
	D:PHI(I,NRG)	Q:BETA(I,NRG)

$REPORT:
	V:X(I,RK)	D:P(RK)	DEMAND:H(I)

$OFFTEXT
$SYSINCLUDE mpsgeset MGE9

*== 4. Computation of equilibrium ==*

$INCLUDE MGE9.GEN
SOLVE MGE9 USING MCP;

*	Convert A to per-unit coefficients:

A.L(RK,G)$Q.L(G) = A.L(RK,G)/Q.L(G);

*== 5. Accounting (post-optimal calculations) and reporting ==*

* Declare sets for mapping

 SET  GG         Sectors  / FOOD, TEXTILE, TV, HOUSEHOLD, NATIONAL /

      CORR(GG,G) Map sector to goods / FOOD.FOOD, TEXTILE.TEXTILE, TV.TV /

      NM         Items   /'CONSUMPT.', ENDOWMENT/;

* Declare parameters (post-optimal variables)

 PARAMETERS
  GDP            Total GDP
  GDPS(G)        Sectoral GDP
  QCONS(K)       Consumer demand by commodity
  QINT(K)        Intermediate demand by commodity
  QQ(K)          Production quantity by commodity
;

  QCONS(RK) = SUM(I, X.L(I,RK));
  QCONS(NRG) = Q.L(NRG);
  QINT(RK) = SUM(G, A.L(RK,G)*Q.L(G));
  QQ(F) = OMEGTOT(F);
  QQ(G) = Q.L(G);

*	Rescale prices so that GDP is scaled to 100:

  GDP = SUM(K, P.L(K)*(QQ(K)-QINT(K)));

  P.L(K) = P.L(K) * 100 / GDP;

  GDP = SUM(K, P.L(K)*(QQ(K)-QINT(K)));

  GDPS(G) = P.L(G)*Q.L(G) - SUM(RG,P.L(RG)*A.L(RG,G))*Q.L(G);

* Prepare tables

* Table 1: Commodity account in quantity terms and equilibrium price

 PARAMETER TABLE1(K,*);
  TABLE1(K,'CONSUMPT.') = QCONS(K);
  TABLE1(K,'INPUT') = QINT(K);
  TABLE1(K,'SUPPLY') = QQ(K);
  TABLE1(K,'IMBALANCE') = QCONS(K)+QINT(K)-QQ(K);
  TABLE1(K,'PRICE') = P.L(K);
  DISPLAY "COMMODITY ACCOUNT IN QUANTITY TERMS",TABLE1;

* Table 2: Commodity account in value terms

 PARAMETER TABLE2(KT,*);
  TABLE2(K,'CONSUMPT.') = P.L(K)*QCONS(K);
  TABLE2(K,'INPUT') = P.L(K)*QINT(K);
  TABLE2(K,'SUPPLY') = P.L(K)*QQ(K);
  TABLE2('TOTAL','CONSUMPT.') = SUM(K, TABLE2(K,'CONSUMPT.'));
  TABLE2('TOTAL','INPUT') = SUM(K, TABLE2(K,'INPUT'));
  TABLE2('TOTAL','SUPPLY') = SUM(K, TABLE2(K,'SUPPLY'));
  DISPLAY "COMMODITY ACCOUNT IN VALUE TERMS",TABLE2;

* Table 3: Consumption and revenue by class

 PARAMETER TABLE3(NM,IT,KT);
  TABLE3('CONSUMPT.',I,RK) = P.L(RK)*X.L(I,RK);
  TABLE3('CONSUMPT.',I,NRG) = PHI.L(I,NRG)*Q.L(NRG);
  TABLE3('ENDOWMENT',I,F) = P.L(F)*OMEGA(I,F);
  TABLE3('CONSUMPT.',I,'TOTAL') = SUM(K, TABLE3('CONSUMPT.',I,K));
  TABLE3('ENDOWMENT',I,'TOTAL') = SUM(K, TABLE3('ENDOWMENT',I,K));
  TABLE3('CONSUMPT.','NATIONAL',K) = SUM(I, TABLE3('CONSUMPT.',I,K));
  TABLE3('ENDOWMENT','NATIONAL',K) = SUM(I, TABLE3('ENDOWMENT',I,K));
  TABLE3('CONSUMPT.','NATIONAL','TOTAL')
        = SUM(I, TABLE3('CONSUMPT.',I,'TOTAL'));
  TABLE3('ENDOWMENT','NATIONAL','TOTAL')
        = SUM(I, TABLE3('ENDOWMENT',I,'TOTAL'));
* option with three decimals 1 index as row (NM), 2 as columns (IT,KT)
  OPTION TABLE3:3:1:2;
  DISPLAY "CONSUMPTION AND REVENUE BY CLASS",TABLE3;

* Table 4: Value added by sector

 PARAMETER TABLE4(GG);
  TABLE4(GG) = SUM(G $ CORR(GG,G), GDPS(G));
  TABLE4('HOUSEHOLD') = GDP - SUM(G,GDPS(G));
  TABLE4('NATIONAL') = GDP;
  OPTION TABLE4:3:0:1;
  DISPLAY "VALUE ADDED BY SECTOR",TABLE4;
