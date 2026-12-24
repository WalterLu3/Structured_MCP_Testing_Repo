*! title: CGE with international trade (equation 4.8) AGE4
*! source: MCPLIB, keyzer/mge4a
*! reference: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below); Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of keyzer/mge4a.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michiel A. Keyzer: AGE models of Ginsburgh and Keyzer (1997), The Structure of Applied General Equilibrium Models, in MPSGE form (comments below).
* Unchanged apart from this header.
$ONTEXT
-----------------------------------------------------------------------------
Notes:

(i)  I don't understand the difference between QM and QMB in the original
model.  For simplicity I have assumed that import quantities are exogenous.

(ii) I don't understand the role of variable RHO, nor do I understand the 
role of PM(M).  I have simply fixed the quantity of imports and let the
market determine relative prices.

(iii) I did not understand the nominal transfer PROFW(I).   Fortunately,
the values are all zero so it is not a source of difference.

-----------------------------------------------------------------------------
AGE4A: International trade
By M.A. Keyzer
-----------------------------------------------------------------------------
International trade is introduced by treating exports as the demand by an
additional consumer who earns the imports as revenue (see equation 4.8 of
Ginsburgh & Keyzer (1997): 'The structure of applied general equilibrium
models'). Though this model structure is often used in CGE-modelling, it has
the severe limitation that equilibrium may not exist because of
unboundedness in prices. The problem is due to the specification of the
budget equation of the exporter whose income is equal to the countries
imports (plus remittances). In this case, it may happen that the export
price reaches infinity enabling the country to purchase very large
quantities of imports, especially if substitution elasticities on imports
are high. The problem is easily recognized in the welfare format, where the
program's constraint set can become unbounded.
-----------------------------------------------------------------------------
$OFFTEXT

* == Dollar control commands ==*
$TITLE CGE with international trade (equation 4.8) AGE4
* suppress some print
$OFFSYMXREF
$OFFDOLLAR
$INLINECOM { }

*== 1. Declare and initialize sets ==*

 SET  LABELS {to keep order}        / 'CONSUMPT.', INPUT, EXPORT, AVAILABLE,
                                       IMBALANCE, PRICE, ENDOWMENT, FOOD,
                                       TEXTILE, HOUSEHOLD, EXPORTS, IMPORTS,
                                       NATIONAL /

      IT     Consumer aggregates    / FARMER, WORKER, EMPLOYER, EXPORTER,
                                      NATIONAL /
      I(IT)  Consumers              / FARMER, WORKER, EMPLOYER, EXPORTER /
      ID(I)  Dom. Consumers         / FARMER, WORKER, EMPLOYER/
      IE(I)  Exporter               / EXPORTER/

      KT    Commodity aggregates    / FOOD, TEXTILE, LABOUR, EQUIPMENT,
                                      FUELIMP, BEER, EXPORTABLE, TOTAL /
      K(KT) Commodities             / FOOD, TEXTILE, LABOUR, EQUIPMENT,
                                      FUELIMP, BEER, EXPORTABLE /
      G(K)  Goods                   / FOOD, TEXTILE, EXPORTABLE /
      F(K)  Factors                 / LABOUR, EQUIPMENT /
      M(K)  Imports                 / FUELIMP, BEER /
;

      ALIAS (G, GP);
      ALIAS (K, KP);

*== 2. Parameters and Tables ==*

 PARAMETERS
      A0(K,G)     input output constants
      A1(G)       input output substitution elasticities
      BETA(I,K)   budget shares
      COMMIT(I,K) committed consumption
      OMEGA(ID,F) endowments
      OMEGTOT(F)  total endowments
      PM(M)       import price
      PNORM       price norm
      PROFW(I)    foreign profits
      QMB(M)      imports (fixed)
;

 TABLE A0(K,G) input output coefficients

                FOOD      TEXTILE EXPORTABLE
 FOOD          0.00         0.0      10.0
 TEXTILE       0.00         0.0       0.0
 LABOUR       21.39         3.4       0.0
 EQUIPMENT    10.00         1.0       0.0
 FUELIMP      12.25         2.1       0.0
 BEER         10.00         1.0
 EXPORTABLE
;

 PARAMETER A1(G) Input output substitution elasticities

              / FOOD 2., TEXTILE .2, EXPORTABLE .3/
*.               / FOOD .001, TEXTILE .001, EXPORTABLE .001/
;
 TABLE BETA(I,K) Budget shares

                 FOOD     TEXTILE      LABOUR   EQUIPMENT  FUELIMP  EXPORTABLE
 FARMER          .461        .239        .130        .170    0.0       0.0
 WORKER          .532        .128        .180        .160    0.0       0.0
 EMPLOYER        .263        .137        .080        .420    0.1       0.0
 EXPORTER        .000        .000        .100        .100    0.0       0.8
 ;

 TABLE COMMIT(I,K) Committed consumption

                 FOOD     TEXTILE      LABOUR   EQUIPMENT  FUELIMP  EXPORTABLE
 FARMER          0        0             0.          0.      0.        0.
 WORKER          0        0             0.          0.      0.        0.
 EMPLOYER        0        0             0.          0.      0.        0.
 EXPORTER        0.       0             0.          0.      0.        0.
 ;

 TABLE OMEGA(ID,F) Factor endowments

               LABOUR   EQUIPMENT
 FARMER        10.0       10.0
 WORKER        20.0        0.0
 EMPLOYER      10.0       20.0
;

* Total endowments
  OMEGTOT(F) = SUM(ID,OMEGA(ID,F));

* Price normalization
  PNORM = 100.;

 PARAMETERS PM(M) Import price

  /FUELIMP        100., BEER     200/
;

 PARAMETERS PROFW(I) Foreign profits
 /
 FARMER          0.0
 WORKER          0.0
 EMPLOYER        0.0/
;
 PROFW('EXPORTER') = -SUM(ID, PROFW(ID));


parameter abar;  abar(k,g) = a0(k,g) * sum(kp, a0(kp,g))**(-A1(g));

*== 3. Variables, equations and model definition ==*

$ONTEXT

$MODEL:MGE4A

$SECTORS:
	Q(G)	! Sectoral output

$COMMODITIES:
	P(K)	! Market price of goods

$CONSUMERS:
	H(I)	! All consumers (including export demand agent)

$PROD:Q(G)  S:A1(G)
	O:P(G)	Q:1
	I:P(K)	Q:ABAR(K,G)

$REPORT:
	V:D(K,G)	I:P(K)	PROD:Q(G)

$DEMAND:H(ID)  s:1
	E:P(K)	Q:(-COMMIT(ID,K))
	E:P(F)	Q:OMEGA(ID,F)
	D:P(K)	Q:BETA(ID,K)

$DEMAND:H(IE)  s:1
	E:P(K)	Q:(-COMMIT(IE,K))
	E:P(M)	Q:QMB(M)
	D:P(K)	Q:BETA(IE,K)

$REPORT:
	V:C(I,K)$BETA(I,K)	D:P(K)	DEMAND:H(I)

$OFFTEXT
$SYSINCLUDE mpsgeset MGE4A

QMB(M) = 90;

* == 4. Computation of equilibrium ==*

$INCLUDE MGE4A.GEN
SOLVE mge4a USING MCP;

*	Scale the equilibrium prices:

P.L(K) = P.L(K) * PNORM / (SUM(F, P.L(F)*OMEGTOT(F)) + SUM(M, P.L(M)*QMB(M)));


* ==* 5. Accounting (post-optimal calculations) and reporting ==*

* Declare sets for mapping

 SET  GG         Sectors            / FOOD, TEXTILE, HOUSEHOLD, EXPORTER,
                                      NATIONAL /

      CORR(GG,G) Mapping sectors to goods
                                    / FOOD.FOOD, TEXTILE.TEXTILE,
                                      EXPORTER.EXPORTABLE /

      NM         Items              /'CONSUMPT.', ENDOWMENT /
;


 PARAMETERS

  GDP            Total GDP
  GDPS(G)        Sectoral GDP
  PABS(K)        Nominal price
  QCONS(K)       Consumer demand by commodity
  QEXP(K)        Exported quantity by commodity
  QINT(K)        Intermediate demand quantity by commodity
  QQ(K)          Domestic availability by commodity
;
  QCONS(K) = SUM(ID, C.L(ID,K));
  QEXP(K) =  SUM(IE, C.L(IE,K));
  QINT(K) = SUM(G, D.L(K,G));
  QQ(F) = OMEGTOT(F);
  QQ(G) = Q.L(G);
  QQ(M) = QMB(M);
  GDP = SUM(F, P.L(F)*OMEGTOT(F));
  GDPS(G) = P.L(G)*Q.L(G) - SUM(GP,P.L(GP)*D.L(GP,G)) - SUM(M,P.L(M)*D.L(M,G));
  DISPLAY GDPS;

* Table 1: Commodity account in quantity terms

 PARAMETER TABLE1(K,*);
  TABLE1(K,'CONSUMPT.') = QCONS(K);
  TABLE1(K,'INPUT') = QINT(K);
  TABLE1(K,'EXPORT') = QEXP(K);
  TABLE1(K,'AVAILABLE') = QQ(K);
  TABLE1(K,'IMBALANCE') = QCONS(K)+QINT(K)+QEXP(K)-QQ(K);
  TABLE1(K,'PRICE') = P.L(K);
  DISPLAY "COMMODITY ACCOUNT IN QUANTITY TERMS",TABLE1;

* Table 2: Commodity account in value terms

 PARAMETER TABLE2(KT,*);
  TABLE2(K,'CONSUMPT.') = P.L(K)*QCONS(K);
  TABLE2(K,'INPUT') = P.L(K)*QINT(K);
  TABLE2(K,'EXPORT') = P.L(K)*QEXP(K);
  TABLE2(K,'AVAILABLE') = P.L(K)*QQ(K);
  TABLE2('TOTAL','CONSUMPT.') = SUM(K, TABLE2(K,'CONSUMPT.'));
  TABLE2('TOTAL','INPUT') = SUM(K, TABLE2(K,'INPUT'));
  TABLE2('TOTAL','EXPORT') = SUM(K, TABLE2(K,'EXPORT'));
  TABLE2('TOTAL','AVAILABLE') = SUM(K, TABLE2(K,'AVAILABLE'));
  DISPLAY "COMMODITY ACCOUNT IN VALUE TERMS",TABLE2;

* Table 3: Consumption and revenue by class

 PARAMETER TABLE3(NM,IT,KT);
  TABLE3('CONSUMPT.',ID,K) = P.L(K)*C.L(ID,K);
  TABLE3('ENDOWMENT',ID,F) = P.L(F)*OMEGA(ID,F);
  TABLE3('CONSUMPT.',ID,'TOTAL') = SUM(K, TABLE3('CONSUMPT.',ID,K));
  TABLE3('ENDOWMENT',ID,'TOTAL') = SUM(K, TABLE3('ENDOWMENT',ID,K));
  TABLE3('CONSUMPT.','NATIONAL',K) = SUM(ID, TABLE3('CONSUMPT.',ID,K));
  TABLE3('ENDOWMENT','NATIONAL',K) = SUM(ID, TABLE3('ENDOWMENT',ID,K));
  TABLE3('CONSUMPT.','NATIONAL','TOTAL')
        = SUM(ID, TABLE3('CONSUMPT.',ID,'TOTAL'));
  TABLE3('ENDOWMENT','NATIONAL','TOTAL')
        = SUM(ID, TABLE3('ENDOWMENT',ID,'TOTAL'));
  OPTION TABLE3:3:1:2;
  DISPLAY "CONSUMPTION AND REVENUE BY CLASS", TABLE3;

* Table 4: Foreign account

 PARAMETER TABLE4(*,I,KT);
  TABLE4('EXPORTS',IE,K) = P.L(K)*QEXP(K);
  TABLE4('IMPORTS',IE,M) = P.L(M)*QQ(M);
  TABLE4('EXPORTS',IE,'TOTAL') = SUM(K, TABLE4('EXPORTS',IE,K));
  TABLE4('IMPORTS',IE,'TOTAL') = SUM(K, TABLE4('IMPORTS',IE,K));
  DISPLAY "FOREIGN ACCOUNT",TABLE4;

* Table 5: Value added by sector

 PARAMETER TABLE5(GG);
  TABLE5(GG) = SUM(G $ CORR(GG,G), GDPS(G));
  TABLE5('HOUSEHOLD') = GDP - SUM(G,GDPS(G));
  TABLE5('NATIONAL') = GDP;
  OPTION TABLE5:3:0:1;
  DISPLAY "VALUE ADDED BY SECTOR",TABLE5;
