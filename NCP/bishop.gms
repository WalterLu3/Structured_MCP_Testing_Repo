*! title: Milk processing LP recast as an MCP limiting the number of fluid plants (Bishop)
*! source: MCPLIB, bishop
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of bishop.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: a message to Michael Ferris from the model's author, quoted at the top of the file.
* An option statement setting solver limits (with listing options) commented out.
$ontext
Michael:

Thanks in advance for trying to help me out.  I've attached the code as a
text file called bishop.gms.  If for any reason it's unusable when you get
it, just let me know and I could tell you from where you could ftp it.

The code is all set to solve an LP first and then use the LP solution to
start the MCP. (Letting the MCP be the same problem as the LP and starting
the MCP with all variables set equal to 1 yields an identical solution to
the LP)  The present MCP differs from the LP in that 4 new constraints and 4
new variables have been added.  What I'm trying to do is limit the number of
fluid plants that can appear in the solution, i.e. a yes-no decision about
starting up plants.

New Variables:   PLTNO(I,P), NEW1PR(I,P), NEW2PR(P), NEW3PR(I,P)
New Constraints: NEW1(I,P), NEW2(P), NEW3(I,P), PLTNOPROF(I,P)

To make the MCP equivalent to the LP, take the 4 constraints out of the
solve statement (obviously) and remove the second line from the constriant
called QTYPROF.

Thanks again,
Phil.
$offtext
* MCP1.GMS
*
* Last modified by Phillip M. Bishop   1/21/97
* 
* Trying to reformulate USDSS/LP as an MCP 
* 

$OFFUPPER  OFFSYMXREF  OFFSYMLIST  OFFUELLIST  OFFUELXREF

SETS
  IP      intermediate products      /CR,SK,NDM,ICM /
  P       plants or products         /FM,ST,CH,BT,PD /
  C       components                 /FAT,SNF /
*  PS      plant size                 /MED, LGE /
  PS      plant size                 /LGE /
  BP(P)   types of balancing plants  /ST,CH,BT,PD /
  CM(IP)  cream                      /CR /
  SM(IP)  skim milk                  /SK /
  ND(IP)  nonfat dry milk            /NDM /
  IM(IP)  ice-cream mix              /ICM /
  FLU(P)  fluid plants or products   /FM /
  SFT(P)  soft plants or products    /ST /
  CHE(P)  cheese plants or products  /CH /
  BUT(P)  butter plants or products  /BT /
  PDR(P)  powder plants or products  /PD /
  FT(C)   the fat component          /FAT /
  SF(C)   the snf component          /SNF /
  STATES  /
    AL, AR, AZ, CA, CO, CT, DE, FL, GA, IA, ID, IL, IN, KS, KY, LA, MA,
    MD, ME, MI, MN, MO, MS, MT, NC, ND, NE, NH, NJ, NM, NV, NY, OH, OK,
    OR, PA, RI, SC, SD, TN, TX, UT, VA, VT, WA, WI, WV, WY, US /
  I       cities   /
  AZPHOENIX ,    CALOS_ANGE,    FLMIAMI   ,    FLORLANDO ,    IDJEROME,
  IDNAMPA   ,    INFORT_WAY,    INNEW_ALBA,    NYCORTLAND,    NYGOSHEN,
  TXNAVASOTA,    WICROSS_PL,    Z_IMPS_HO ,    Z_IMPS_NW ,    Z_IMPS_SF,
  Z_ZEXPORTS,    Z_ZSTOCKS   /; 

ALIAS (I,J), (I,II), (P,PP), (C,CC);

SETS
  ALLFM(I) all nodes with fluid plants /
    AZPHOENIX,  CALOS_ANGE, FLMIAMI,    IDNAMPA,    INNEW_ALBA, NYGOSHEN,
    TXNAVASOTA  /

  ALLST(I) all nodes with soft plants

  ALLCH(I) all nodes with cheese plants /
    AZPHOENIX,  FLORLANDO,  IDJEROME,   INFORT_WAY, NYCORTLAND, WICROSS_PL,
    Z_IMPS_HO,  Z_IMPS_NW,  Z_IMPS_SF   /

  ALLBT(I) all nodes with butter plants
  ALLPD(I) all nodes with powder plants

  NONUS(I) all nodes not in 48 contiguous states  /
    Z_IMPS_HO,  Z_IMPS_NW,  Z_IMPS_SF,  Z_ZEXPORTS, Z_ZSTOCKS   /

  IMPS(I)  all import nodes   /
    Z_IMPS_HO,  Z_IMPS_NW,  Z_IMPS_SF  /

  CSEX(I)  CCC purchases and exports and stock changes  /
    Z_ZEXPORTS, Z_ZSTOCKS   /

  ACTIMP(I,P)     product P processed at node I in the import sector /
   (Z_IMPS_HO,Z_IMPS_NW,Z_IMPS_SF).(CH,BT,PD)  /;

  ALLST(I) = YES$ALLFM(I);
  ALLBT(I) = YES$ALLCH(I);
  ALLPD(I) = YES$ALLCH(I);

TABLE RMSUP(I,*)  raw milk supply data
                     FAT         SNF         QTY
  AZPHOENIX       3.5961      8.7039 257563.1060
  FLORLANDO       3.4244      8.6003  39203.8030
  IDJEROME        3.5489      8.6753  49682.0540
  INFORT_WAY      3.6027      8.7077 386116.1780
  NYCORTLAND      3.6114      8.7131 550008.7760
  WICROSS_PL      3.7214      8.7794  82491.9350
  Z_IMPS_HO      12.3670     16.0970   2000.0000
  Z_IMPS_NW      12.3670     16.0970   2000.0000
  Z_IMPS_SF      12.3670     16.0970   2000.0000 ;

PARAMETER RMCOMP(I,C);
  RMCOMP(I,'FAT') = RMSUP(I,'FAT')/100;
  RMCOMP(I,'SNF') = RMSUP(I,'SNF')/100;
  RMSUP(I,'QTY')  = RMSUP(I,'QTY')*1.0;

TABLE DEMQTY(J,P)  final demand quantities
                    FM          ST          CH          BT          PD
  AZPHOENIX   12320.1641   2064.5936   1341.3474    254.9653    271.9674
  CALOS_ANGE  69057.6133  12322.7526   8005.9781   1521.7878   1623.2675
  FLMIAMI     47079.3683   8265.9365   6163.7632   1038.6585   1601.3610
  IDNAMPA     38054.2436   7174.5523   5451.3112   1076.3368   1157.8796
  INNEW_ALBA 133272.5376  24486.2748  18178.4883   3393.9495   4205.0051
  NYGOSHEN   126052.0121  21488.9596  15747.6823   3354.9594   3138.0725
  TXNAVASOTA  65229.4021  10774.0652   7619.2100   1323.7063   1855.1668
  Z_ZEXPORTS                            486.3516   1668.3356   1795.5144
  Z_ZSTOCKS                             781.4000    225.0000     30.4000 ;

TABLE FCOMP(J,P)  fat composition of final demand
                    FM          ST          CH          BT          PD
  AZPHOENIX       3.0650      7.7475     28.0911     81.1100      5.6261
  CALOS_ANGE      2.7668      7.7475     28.0911     81.1100      5.6261
  FLMIAMI         2.3587      7.7475     28.0911     81.1100      5.6261
  IDNAMPA         2.7082      7.7475     28.0911     81.1100      5.6261
  INNEW_ALBA      2.4191      7.7475     28.0911     81.1100      5.6261
  NYGOSHEN        3.0271      7.7475     28.0911     81.1100      5.6261
  TXNAVASOTA      2.5366      7.7475     28.0911     81.1100      5.6261
  Z_ZEXPORTS                             32.2900     81.1100      8.0665
  Z_ZSTOCKS                              30.5600     81.1100      2.5060 ;

TABLE SCOMP(J,P)  snf composition of final demand
                    FM          ST          CH          BT          PD
  AZPHOENIX       8.7425     10.7377     83.0430      3.0200     52.8625
  CALOS_ANGE      8.9674     10.7377     83.0430      3.0200     52.8625
  FLMIAMI         8.7998     10.7377     83.0430      3.0200     52.8625
  IDNAMPA         8.7999     10.7377     83.0430      3.0200     52.8625
  INNEW_ALBA      8.7279     10.7377     83.0430      3.0200     52.8625
  NYGOSHEN        8.6966     10.7377     83.0430      3.0200     52.8625
  TXNAVASOTA      8.7380     10.7377     83.0430      3.0200     52.8625
  Z_ZEXPORTS                             89.6820      3.0200     59.6558
  Z_ZSTOCKS                              83.1690      3.0200     49.6870 ;

PARAMETER
  DEMCOMP(J,P,C) combined fat and snf composition of demand ;
* SCOMP(J,'CH') = SCOMP(J,'CH')*3.0;
  DEMCOMP(J,P,'FAT') = FCOMP(J,P)/100;
  DEMCOMP(J,P,'SNF') = SCOMP(J,P)/100;
  DEMQTY(J,P) = DEMQTY(J,P)*1.0;

TABLE COORDS(I,*) lat-long and X-Y coordinates and price indices
                LAT     LONG        X        Y     WAGE    FUTIL    MUTIL
AZPHOENIX     33.45  -112.07      117     -334     1.02     1.05     1.03
CALOS_ANGE    34.05  -118.25       65     -317     1.05     1.23     1.20
FLMIAMI       25.77   -80.18      409     -416     0.97     1.55     1.73
FLORLANDO     28.55   -81.38      393     -389     0.98     1.30     1.33
IDJEROME      42.73  -114.52      115     -234     0.93     0.78     0.76
IDNAMPA       43.57  -116.57      102     -222     0.94     0.78     0.76
INFORT_WAY    41.07   -85.13      344     -262     1.22     0.88     0.88
INNEW_ALBA    38.30   -85.82      341     -292     1.01     0.88     0.88
NYCORTLAND    42.60   -76.18      410     -235     1.08     1.10     1.07
NYGOSHEN      41.40   -74.33      427     -244     1.06     1.04     1.04
TXNAVASOTA    30.38   -96.08      256     -379     0.85     0.88     0.88
WICROSS_PL    43.15   -90.00      304     -243     1.18     0.90     0.89
Z_IMPS_HO     27.00   -93.00      270     -405     1.00     1.00     1.00
Z_IMPS_NW     40.00   -73.00      462     -251     1.00     1.00     1.00
Z_IMPS_SF     37.67  -124.00       27     -270     1.00     1.00     1.00
Z_ZEXPORTS    25.00   -90.00      285     -415     1.00     1.00     1.00
Z_ZSTOCKS     25.00   -94.00      269     -426     1.00     1.00     1.00 ;

TABLE DIST(I,J)        
           AZPHOENIX  CALOS_ANGE     FLMIAMI   FLORLANDO    IDJEROME     IDNAMPA  INFORT_WAY  INNEW_ALBA  NYCORTLAND
AZPHOENIX                    364        2347        2133         924        1049        1865        1764        2468
CALOS_ANGE       364                    2711        2497         913         988        2211        2110        2814
FLMIAMI         2347        2711                     214        2702        2827        1311        1108        1329
FLORLANDO       2133        2497         214                    2488        2613        1097         894        1115
IDJEROME         924         913        2702        2488                     125        1715        1755        2312
IDNAMPA         1049         988        2827        2613         125                    1840        1880        2437
INFORT_WAY      1865        2211        1311        1097        1715        1840                     227         610
INNEW_ALBA      1764        2110        1108         894        1755        1880         227                     742
NYCORTLAND      2468        2814        1329        1115        2312        2437         610         742
NYGOSHEN        2501        2847        1299        1085        2366        2491         651         775         170
TXNAVASOTA      1198        1562        1267        1053        1715        1840        1192        1011        1741
WICROSS_PL      1858        2090        1538        1324        1551        1676         313         452         910
Z_IMPS_HO       1186        1550        1202         988        1769        1894        1154         971        1678
Z_IMPS_NW       2464        2810        1230        1016        2353        2478         638         738         209
Z_IMPS_SF        786         422        3079        2865         696         694        2336        2362        2933
         +  NYGOSHEN  TXNAVASOTA  WICROSS_PL   Z_IMPS_HO   Z_IMPS_NW   Z_IMPS_SF
AZPHOENIX       2501        1198        1858        1186        2464         786
CALOS_ANGE      2847        1562        2090        1550        2810         422
FLMIAMI         1299        1267        1538        1202        1230        3079
FLORLANDO       1085        1053        1324         988        1016        2865
IDJEROME        2366        1715        1551        1769        2353         696
IDNAMPA         2491        1840        1676        1894        2478         694
INFORT_WAY       651        1192         313        1154         638        2336
INNEW_ALBA       775        1011         452         971         738        2362
NYCORTLAND       170        1741         910        1678         209        2933
NYGOSHEN                    1713         964        1648          71        2987
TXNAVASOTA      1713                    1196          67        1644        1968
WICROSS_PL       964        1196                    1248         951        2172
Z_IMPS_HO       1648          67        1248                     500         500
Z_IMPS_NW         71        1644         951         500                     500
Z_IMPS_SF       2987        1968        2172         500         500 
   ;

SCALARS
  CHSNFPROP  proportion SNF at CH plts from RM        /0.5 /
  STSNFPROP  proportion SNF at ST plts from ICM       /0.5 /
  K          number of FM plants in the Mark problem  /3  /
  STDFAT     standardized fat test                    /0.035  /
  STDSNF     standardized snf test                    /0.0862 /
  CLIIDIFF   class II differential                    /0.30 /
  BFP2       BFP lagged 2 months
  BFP0       BFP in current month ;

PARAMETERS
  OS(I)        operating surplus
  WEIGHT(I,J)  GVWs  ;
 
  OS(I)$(NOT NONUS(I)) = 0.15;
  WEIGHT(I,J) = 80000 ;

SETS
  INTPLT(IP,P,PP) interplant mvmts defined on basis of IP type from P to PP
 /CR.FM.(ST,CH,BT)
  CR.CH.BT
  CR.PD.(ST,CH,BT)
  SK.BT.PD
  NDM.PD.(ST,CH)
  ICM.(FM,PD).ST  /

  ALLSUP(I)         all nodes at which raw milk is supplied
  SUP48(I)          nodes in the 48 states which supply raw milk
  ALLDEM(J)         all nodes at which products are demanded
  DEM48(J)          nodes in the 48 states which demand products
  DEMPROD(J,P)      demand of product P at node J
  ALLPLT(I)         all nodes with plants of any type
  PLT48(I)          nodes in the 48 states with plants of any type
  ACT48(I,P)        product P processed at node I in the 48 states
  ASSFLOW(I,II,P)   allowable raw milk assembly flows
  RPYES(I,P,C)      allowable receiving-processing activities
  INTFLOW(I,P,J,PP,IP)  allowable interplant flows
  DISTFLOW(I,J,P)   allowable final product flows  ;

  ALLSUP(I)    = YES$(RMSUP(I,'QTY') GT 0);
  SUP48(I)     = YES$(ALLSUP(I) AND NOT NONUS(I));
  ALLDEM(I)    = YES$(SUM(P, DEMQTY(I,P)) GT 0);
  DEM48(I)     = YES$(ALLDEM(I) AND NOT NONUS(I));
  DEMPROD(I,P) = YES$(DEMQTY(I,P) GT 0);
  ALLPLT(I)    = YES$(ALLFM(I) OR ALLST(I) OR ALLCH(I) OR ALLBT(I) OR ALLPD(I));
  PLT48(I)     = YES$(NOT NONUS(I) AND ALLPLT(I));
  ACT48(I,P)   = YES$(PLT48(I)*(     (ALLFM(I)*FLU(P)) + (ALLST(I)*SFT(P))
	       + (ALLCH(I)*CHE(P)) + (ALLBT(I)*BUT(P)) + (ALLPD(I)*PDR(P))));
  ASSFLOW(I,II,P)      = YES$(SUP48(I)*ACT48(II,P) + IMPS(I)*ACTIMP(II,P));
  RPYES(I,P,C)         = YES$(ACT48(I,P) + ACTIMP(I,P));
  INTFLOW(I,P,J,PP,IP) = YES$(ACT48(I,P)*INTPLT(IP,P,PP)*ACT48(J,PP) +
                             ACTIMP(I,P)*INTPLT(IP,P,PP)*ACTIMP(J,PP));
  DISTFLOW(I,J,P)      = YES$(ACT48(I,P)*DEMPROD(J,P)
		       + ACTIMP(I,P)*DEM48(J)*DEMPROD(J,P));

*
* The next 2 lines apply only to the "MARK" problem
$ontext
  DISTFLOW(I,J,'FM') = NO;
  DISTFLOW(I,J,'FM') = YES$(ACT48(I,'FM')*DEMPROD(J,'FM') AND DIST(I,J) LE 1300);
$offtext
* End MARK stuff here
*

*
* Declare the composition of intermediate products, the fixed and variable
* plant costs, and plant capacities.
* Use the distance, weight, and plant cost and capacity data, and the wage
* and utilities indices to compute the assembly, interplant, processing,
* and distribution costs.
*

TABLE IPCOMP(IP,C)  composition of intermediate products
            FAT       SNF
  CR        .40      .054
  SK        .00       .09
  NDM       .00       .96
  ICM      .132     .0995 ;

*
* Eric's New Costs
*

$ontext

PARAMETERS
  WSCALAR(P)        scalar on the wage price index in processing costs /
             FM 0.42,  ST 0.46,  CH 0.50,  BT 0.33,  PD 0.33           /,

  USCALAR(P)        scalar on the utilities price index in processing costs /
             FM 0.09,  ST 0.10,  CH 0.10,  BT 0.17,  PD 0.17                /,

  PCONST(P)         constant factor in processing cost functions  /
             FM 0.49,  ST 0.44,  CH 0.40,  BT 0.50,  PD 0.50      /;

TABLE FCOST(P,PS)   monthly fixed cost to operate plants of size PS
              MED       LGE 
    FM     165000    303000
    ST      50000    180000
    CH     100000    154167
    BT      39896     50999
    PD     119687    152997 ;

TABLE MCOST(P,PS)   variable cost to operate plants of size PS
              MED       LGE 
    FM        243       165
    ST        450       300
    CH       1040       850
    BT        291       241
    PD        489       437 ;

TABLE CAP(P,PS)     monthly plant capacity for plant size PS
              MED       LGE 
    FM       1770
    ST       1000
    CH        285
    BT        227
    PD        641            ;
  CAP(P,'LGE') = 9999999;

PARAMETERS
  ASSCOST(I,J)      assembly costs - raw milk basis
  INTCOST(I,J,IP)   interplant movement costs - product basis
  PROCOSTPS(I,P,PS) per unit processing cost by plant size
  PROCOST(I,P)      per unit processing cost - use in King and Logan deal
  DISTCOST(I,J,P)   distribution costs - product basis
  ;

  ASSCOST(I,J)$(SUP48(I)*PLT48(J)) = 0.0001 + (80000/WEIGHT(I,J))*
    0.35*DIST(I,J)*(0.48 + 0.52*COORDS(I,'WAGE'));
  ASSCOST(I,J)$(IMPS(I)*IMPS(J))   = DIST(I,J);

  INTCOST(I,J,IP)$(PLT48(I)*PLT48(J))    = 3.0 + (80000/WEIGHT(I,J))*
    0.35*DIST(I,J)*(0.48 + 0.52*COORDS(I,'WAGE'));

  INTCOST(I,J,'NDM')$(PLT48(I)*PLT48(J)) = 0.0001 + (80000/WEIGHT(I,J))*
    ((2.2*(DIST(I,J)**0.73))*(0.48 + 0.52*COORDS(I,'WAGE')));
  INTCOST(I,J,IP)$(IMPS(I)*IMPS(J))      = DIST(I,J);

  PROCOSTPS(I,P,PS)$(ACT48(I,P)*FLU(P))  =
    MCOST(P,PS)*(WSCALAR(P)*COORDS(I,'WAGE') + PCONST(P) +
    USCALAR(P)*COORDS(I,'FUTIL'));

  PROCOSTPS(I,P,PS)$(NOT FLU(P) AND ACT48(I,P))  =
    MCOST(P,PS)*(WSCALAR(P)*COORDS(I,'WAGE') + PCONST(P) +
    USCALAR(P)*COORDS(I,'MUTIL'));

  PROCOST(I,P) = ORD(I) + ORD(P);
* PROCOST(I,P) = 0;
  
  DISTCOST(I,J,P)$(DISTFLOW(I,J,P)*FLU(P)) = 0.0001 + (80000/WEIGHT(I,J))*
    ((2.45*(DIST(I,J)**0.73))*(0.48 + 0.52*COORDS(I,'WAGE')));
  DISTCOST(I,J,P)$(DISTFLOW(I,J,P)*SFT(P)) = 0.0001 + (80000/WEIGHT(I,J))*
    ((2.82*(DIST(I,J)**0.73))*(0.48 + 0.52*COORDS(I,'WAGE')));
  DISTCOST(I,J,P)$(DISTFLOW(I,J,P)*CHE(P)) = 0.0001 + (80000/WEIGHT(I,J))*
    ((2.45*(DIST(I,J)**0.73))*(0.48 + 0.52*COORDS(I,'WAGE')));
  DISTCOST(I,J,P)$(DISTFLOW(I,J,P)*BUT(P)) = 0.0001 + (80000/WEIGHT(I,J))*
    ((2.45*(DIST(I,J)**0.73))*(0.48 + 0.52*COORDS(I,'WAGE')));
  DISTCOST(I,J,P)$(DISTFLOW(I,J,P)*PDR(P)) = 0.0001 + (80000/WEIGHT(I,J))*
    ((2.20*(DIST(I,J)**0.73))*(0.48 + 0.52*COORDS(I,'WAGE')));
  DISTCOST(I,J,P)$(PLT48(I)*CSEX(J)) = 0;

$offtext

*
* Old Costs
*

*$ontext
PARAMETERS
  ASSCOST(I,J)     assembly costs - raw milk basis
  INTCOST(I,J,IP)  interplant movement costs - product basis
  PROCOST(I,P)     average per unit processing cost
  FCOST(P)      monthly fixed cost to operate plants of size PS
  MCOST(P)      variable cost to operate plants of size PS
  CAP(P)        monthly plant capacity for plant size PS
  DISTCOST(I,J,P)  distribution costs - product basis
  ;

  ASSCOST(I,J)$(SUP48(I)*PLT48(J))       = 0.0001 + 0.35*DIST(I,J);
  ASSCOST(I,J)$(IMPS(I)*IMPS(J))         = DIST(I,J);

  INTCOST(I,J,IP)$(PLT48(I)*PLT48(J))    = 3.0 + 0.35*DIST(I,J);
  INTCOST(I,J,'NDM')$(PLT48(I)*PLT48(J)) = 600 + 0.29*DIST(I,J); 
*  INTCOST(I,J,'NDM')$(PLT48(I)*PLT48(J)) = 0.29*DIST(I,J); 
  INTCOST(I,J,IP)$(IMPS(I)*IMPS(J))      = DIST(I,J);

*  PROCOST(I,P) = 0;
  PROCOST(I,P) = ORD(I) + ORD(P);
  
  FCOST('FM') = 204600;
  MCOST('FM') = 203;
  CAP(P)      = 9999999;


$ontext 
  FCOST('FM','MED') = 157000;    FCOST('FM','LGE') = 287000;
  FCOST('ST','MED') = 50000;     FCOST('ST','LGE') = 180000;
  FCOST('CH','MED') = 100000;    FCOST('CH','LGE') = 154167;
  FCOST('BT','MED') = 39896;     FCOST('BT','LGE') = 50999;
  FCOST('PD','MED') = 119687;    FCOST('PD','LGE') = 152997;

  MCOST('FM','MED') = 133;       MCOST('FM','LGE') = 60;
  MCOST('ST','MED') = 450;       MCOST('ST','LGE') = 300;
  MCOST('CH','MED') = 1040;      MCOST('CH','LGE') = 850;
  MCOST('BT','MED') = 290;       MCOST('BT','LGE') = 241;
  MCOST('PD','MED') = 489;       MCOST('PD','LGE') = 437;

  CAP('FM','MED')   = 1780;      CAP('FM','LGE')   = 7000;
  CAP('ST','MED')   = 1000;      CAP('ST','LGE')   = 3000;
  CAP('CH','MED')   = 285;       CAP('CH','LGE')   = 750;
  CAP('BT','MED')   = 227;       CAP('BT','LGE')   = 750;
  CAP('PD','MED')   = 641;       CAP('PD','LGE')   = 900;
  CAP(P,'LGE')      = 9999999;
$offtext

  DISTCOST(I,J,'FM')$DISTFLOW(I,J,'FM') = 1.0006*DIST(I,J);
  DISTCOST(I,J,'ST')$DISTFLOW(I,J,'ST') = 1.1906*DIST(I,J);
  DISTCOST(I,J,'CH')$DISTFLOW(I,J,'CH') = 14.437 + 1.1064*DIST(I,J);
  DISTCOST(I,J,'BT')$DISTFLOW(I,J,'BT') = 14.437 + 1.1064*DIST(I,J);
  DISTCOST(I,J,'PD')$DISTFLOW(I,J,'PD') = 0.29*DIST(I,J);
  DISTCOST(I,J,P)$(PLT48(I)*CSEX(J))    = 0;

PARAMETER
  TDCOST(I,J,P)     tot cost of ship'g and proc'g all J's demand of P from I
  ;

  TDCOST(I,J,P)      = (DISTCOST(I,J,P) + MCOST(P))*DEMQTY(J,P);
* DISTCOST(I,J,'FM') = DISTCOST(I,J,'FM')*0;
*$offtext

*
* Regular LP/MIP models from usdss1.gms below this point
*

*
* Declare variables and equations
*

VARIABLES
  OBJ               objective value (cost)

BINARY VARIABLES
  PLTYES(I,P)       yes-no to plant of type P at node I
  PDYES(I,J,P)      yes-no to distribution flow of type P to node J

POSITIVE VARIABLES
  SP(I,II,P)        supply point-to-plant flows of raw milk
  REC(I,P,C)        components in RM received at plants
  INT(I,P,II,PP,IP) interplant transfer of intermediate products
  PROC(I,P,C)       components processed into final products
  QPROC(I,P)        qty proc'd at node I - includes NDM as an interplt
  PD(I,J,P)         plant-to-demand flows of final product
  NPLTS(I,P)        number of plants at node I of type P of size PS
  PDPROP(I,J,P)     PD as a proportion
  PLTNO(I,P)        plt not on - new var for MCP-MIP equiv
  ;

EQUATIONS
  MARKOBJECT        objective function for MARK MIP problem
  LPOBJECT          objective function for LP problem
  ASSEMBLY(I)       raw milk assembly
  OPRES(I)          operating reserve constraint
  RECEIPT(I,P,C)    receiving of components at plants
  INTERPLANT(I,P,C) interplant movements and source-sink component balance
  PROCESS(I,P,C)    processing of components into final products
*  MINSNFCH(I,*,*)   minimum SNF from RM requirement at CH plants
*  MAXSNFST(I,*,*)   maximum SNF from ICM at Soft plants
  QTYPROC(I,P)      add up qty processed at each plant
  DEMAND(J,P)       final product demand
  MARKCON1(J,P)     constraint 1 for MARK problem
  MARKCON2(I,J,P) constrint 2 for MARK problem
  MARKCON3(P)       constraint 3 for MARK problem
  MARKCON4(I,P)     constraint 4 for MARK problem
  MARKCON5(I,P)     constraint 5 for MARK problem
  MARKCON6(I,J,P)   constraint 6 for MARK problem
  MARKCON7(I,J,P)   constraint 7 for MARK problem
  NEW1(I,P)         first new constraint for MCP-MIP problem
  NEW2(P)           second new constraint for MCP-MIP problem
  NEW3(I,P)         third new constraint for MCP-MIP problem
  ;

MARKOBJECT..
  OBJ =E= SUM((I,II,P)$ASSFLOW(I,II,P), ASSCOST(I,II)*SP(I,II,P)) 
*      +  SUM((I,P,C)$RPYES(I,P,C), REC(I,P,C)) 
       +  SUM((I,P,II,PP,IP)$INTFLOW(I,P,II,PP,IP), INTCOST(I,II,IP)*
          INT(I,P,II,PP,IP))
       +  SUM((I,J,P)$(NOT FLU(P) AND DISTFLOW(I,J,P)),
	  DISTCOST(I,J,P)*PD(I,J,P))
       +  SUM((I,J,P)$(DISTFLOW(I,J,P)*FLU(P)),
	  TDCOST(I,J,P)*PDPROP(I,J,P) + FCOST(P)*NPLTS(I,P));

LPOBJECT..
  OBJ =E= SUM((I,II,P)$ASSFLOW(I,II,P), ASSCOST(I,II)*SP(I,II,P)) 
*      +  SUM((I,P,C)$RPYES(I,P,C), REC(I,P,C)) 
       +  SUM((I,P,II,PP,IP)$INTFLOW(I,P,II,PP,IP),
          INTCOST(I,II,IP)*INT(I,P,II,PP,IP))
       +  SUM((I,P)$(ACT48(I,P) + ACTIMP(I,P)), PROCOST(I,P)*QPROC(I,P))
       +  SUM((I,J,P)$DISTFLOW(I,J,P), DISTCOST(I,J,P)*PD(I,J,P)) ;

ASSEMBLY(I)$ALLSUP(I)..     
  RMSUP(I,'QTY') =G= SUM((II,P)$ASSFLOW(I,II,P), SP(I,II,P));

OPRES(I)$SUP48(I)..
  SUM((II,P)$(ASSFLOW(I,II,P)*BP(P)), SP(I,II,P)) =G= RMSUP(I,'QTY')*OS(I);
  
RECEIPT(I,P,C)$RPYES(I,P,C).. 
  SUM(II$ASSFLOW(II,I,P), RMCOMP(II,C)*SP(II,I,P)) - REC(I,P,C) =G= 0;

INTERPLANT(I,P,C)$RPYES(I,P,C).. 
  REC(I,P,C) +
  SUM((II,PP,IP)$INTFLOW(II,PP,I,P,IP), INT(II,PP,I,P,IP)*IPCOMP(IP,C)) -
  SUM((II,PP,IP)$INTFLOW(I,P,II,PP,IP), INT(I,P,II,PP,IP)*IPCOMP(IP,C)) -
  PROC(I,P,C) =G= 0;

*MINSNFCH(I,'CH','SNF')$(ALLCH(I)*PLT48(I))..
*  REC(I,'CH','SNF') - CHSNFPROP*PROC(I,'CH','SNF') =G= 0;

*MAXSNFST(I,'ST','SNF')$(ALLST(I)*PLT48(I))..
*  STSNFPROP*PROC(I,'ST','SNF') =G= SUM((II,PP)$INTFLOW(II,PP,I,'ST','ICM'),
*  INT(II,PP,I,'ST','ICM')*IPCOMP('ICM','SNF'));

PROCESS(I,P,C)$RPYES(I,P,C)..
  PROC(I,P,C) - SUM(J$DISTFLOW(I,J,P), DEMCOMP(J,P,C)*PD(I,J,P)) =G= 0;

QTYPROC(I,P)$(ACT48(I,P) + ACTIMP(I,P))..
  QPROC(I,P) =G=
  SUM(J$DISTFLOW(I,J,P), PD(I,J,P)) +
  SUM((II,PP)$INTFLOW(I,P,II,PP,'NDM'), INT(I,P,II,PP,'NDM'));

DEMAND(J,P)$DEMPROD(J,P)..
  SUM(I$DISTFLOW(I,J,P), PD(I,J,P)) =G= DEMQTY(J,P) ;

MARKCON1(J,P)$(DEMPROD(J,P)*FLU(P))..
  SUM(I$DISTFLOW(I,J,P), PDPROP(I,J,P)) =E= 1;

MARKCON2(I,J,P)$(DISTFLOW(I,J,P)*FLU(P))..
  NPLTS(I,P) - PDPROP(I,J,P) =G= 0;

MARKCON3(P)$FLU(P)..
  SUM(I$(NOT NONUS(I)), NPLTS(I,P)) =E= K;

MARKCON4(I,P)$(NOT NONUS(I) AND FLU(P))..
  PLTYES(I,P) - NPLTS(I,P) =E= 0;

MARKCON5(I,P)$(NOT NONUS(I) AND FLU(P))..
  CAP(P)*PLTYES(I,P) - SUM(C, PROC(I,P,C)) =G= 0;

MARKCON6(I,J,P)$(DISTFLOW(I,J,P)*FLU(P))..
 PDYES(I,J,P) - PDPROP(I,J,P) =E= 0;

MARKCON7(I,J,P)$(DISTFLOW(I,J,P)*FLU(P))..
  CAP(P)*PDYES(I,J,P) - PD(I,J,P) =G= 0;

NEW1(I,P)$(ALLFM(I)*FLU(P))..
  QPROC(I,P)*PLTNO(I,P) =E= 0;

NEW2(P)$FLU(P)..
  SUM(I$ALLFM(I), PLTNO(I,P)) =E= 4;

NEW3(I,P)$(ALLFM(I)*FLU(P))..
  1 =G= PLTNO(I,P);

MODEL
USDSSLP   /LPOBJECT,   ASSEMBLY, OPRES,    RECEIPT,  INTERPLANT,
           PROCESS,    QTYPROC,  DEMAND /
*          MINSNFCH,   MAXSNFST, PROCESS,  DEMAND /
;

*
* MCP Formulation from here on - add some more variables and constraints
* but also use those already specified
*

POSITIVE VARIABLES
  RMSPR(I)          price of raw milk at supply
  OPPR(I)           price of operational reserve constraint
  RECPR(I,P,C)      price of components received at plants
  INTPR(I,P,C)      price of interplant exchange???
  PROCPR(I,P,C)     price of components shipped from plants
  QPROCPR(I,P)      price of figuring out what QPROC equals
  DEMPR(J,P)        price of final products at demand
  NEW1PR(I,P)       price of the NEW1 constraint
  NEW2PR(P)         price of the NEW2 constraint
  NEW3PR(I,P)       price of the NEW3 constraint
  ;

EQUATIONS
  ASSPROF(I,II,P)   zero profit condition for raw milk assembly
  RECPROF(I,P,C)    zero profit condition for component receiving
  INTPROF(I,P,II,PP,IP) zero profit condition for interplants
  PROCPROF(I,P,C)   zero profit condition for component processing
  QTYPROF(I,P)      zero profit condition for product processing
  DISTPROF(I,J,P)   zero profit condition for distribution
  PLTNOPROF(I,P)    zero profit condition for turning plts off
  ;
  
ASSPROF(I,II,P)$ASSFLOW(I,II,P)..
  RMSPR(I)$ALLSUP(I) + ASSCOST(I,II) - OPPR(I)$(SUP48(I)*BP(P)) =G=
  SUM(C$RPYES(II,P,C), RECPR(II,P,C)*RMCOMP(I,C));

RECPROF(I,P,C)$RPYES(I,P,C)..
  RECPR(I,P,C) =G= INTPR(I,P,C);

INTPROF(I,P,II,PP,IP)$INTFLOW(I,P,II,PP,IP)..
  SUM(C, INTPR(I,P,C)*IPCOMP(IP,C)) + INTCOST(I,II,IP) +
  QPROCPR(I,P)$(ALLPD(I)*PDR(P)*ND(IP)) =G=
  SUM(C, INTPR(II,PP,C)*IPCOMP(IP,C));

PROCPROF(I,P,C)$RPYES(I,P,C)..
  INTPR(I,P,C) =G= PROCPR(I,P,C);

QTYPROF(I,P)$(ACT48(I,P) + ACTIMP(I,P))..
  PROCOST(I,P) =G= QPROCPR(I,P)
  + (NEW1PR(I,P)*PLTNO(I,P))$(ALLFM(I)*FLU(P));

DISTPROF(I,J,P)$DISTFLOW(I,J,P)..
  SUM(C, PROCPR(I,P,C)*DEMCOMP(J,P,C)) + DISTCOST(I,J,P) + 
  QPROCPR(I,P) =G= DEMPR(J,P);

PLTNOPROF(I,P)$(ALLFM(I)*FLU(P))..
  NEW3PR(I,P) =G= NEW1PR(I,P)*QPROC(I,P) + NEW2PR(P);
  

MODEL
  USDSSMCP  /
  ASSEMBLY.RMSPR,  OPRES.OPPR,       RECEIPT.RECPR,  INTERPLANT.INTPR,
  PROCESS.PROCPR,  QTYPROC.QPROCPR,  DEMAND.DEMPR,
  NEW1.NEW1PR,     NEW2.NEW2PR,      NEW3.NEW3PR,
  ASSPROF.SP,      RECPROF.REC,      INTPROF.INT,    PROCPROF.PROC,
  QTYPROF.QPROC,   DISTPROF.PD,      PLTNOPROF.PLTNO  /
  ;


*
* Set Solve Options and Solve the Models
*

$ontext
NPLTS.FX(I,P) = 0;
NPLTS.LO(I,P)$FLU(P) = 0;
NPLTS.UP(I,P)$FLU(P) = 1;

PLTYES.FX(I,P) = 0;
PLTYES.LO(I,P)$FLU(P) = 0;
PLTYES.UP(I,P)$FLU(P) = 1;

PDYES.FX(I,J,P) = 0;
PDYES.LO(I,J,P)$(FLU(P)*DISTFLOW(I,J,P)) = 0;
PDYES.UP(I,J,P)$(FLU(P)*DISTFLOW(I,J,P)) = 1;
$offtext


*
* Set some more GAMS options and solve the model
*

* [testing repository: commented out, a solver limit]
* OPTION
* SOLPRINT = OFF,      SYSOUT = OFF,    LIMCOL = 0,    LIMROW = 0,
* ITERLIM  = 5000000,  RESLIM = 40000,  OPTCA  = 0.1,  OPTCR  = 0.1 ;

* SOLVE USDSSLP USING LP MINIMIZING OBJ;

*$ontext
* this is what makes it hard
SP.L(I,II,P)        = 1;
REC.L(I,P,C)        = 1;
INT.L(I,P,II,PP,IP) = 1;
PROC.L(I,P,C)       = 1;
PD.L(I,J,P)         = 1;
RMSPR.L(I)          = 1;
OPPR.L(I)           = 1;
RECPR.L(I,P,C)      = 1;
INTPR.L(I,P,C)      = 1;
PROCPR.L(I,P,C)     = 1;
DEMPR.L(J,P)        = 1;
*$offtext

$ontext
* this is an easy starting point
RMSPR.L(I)      = ASSEMBLY.M(I);
OPPR.L(I)       = OPRES.M(I);
RECPR.L(I,P,C)  = RECEIPT.M(I,P,C);
INTPR.L(I,P,C)  = INTERPLANT.M(I,P,C);
PROCPR.L(I,P,C) = PROCESS.M(I,P,C);
QPROCPR.L(I,P)  = QTYPROC.M(I,P);
DEMPR.L(J,P)    = DEMAND.M(J,P);
NEW1PR.L(I,P)   = 1;
NEW2PR.L(P)     = 1;
NEW3PR.L(I,P)   = 1;
$offtext
OPTION  LIMROW = 0,  LIMCOL = 0,  SOLPRINT = ON;
SOLVE USDSSMCP USING MCP;
*$offtext

$ontext
*
* Compute an 'objective' value for the MCP
*

SCALARS
   ACOSTS     total of all assembly costs       /0/
   RCOSTS     total of all receiving costs      /0/
   ICOSTS     total of all interplant costs     /0/
   PCOSTS     total of all processing costs     /0/
   DCOSTS     total of all distribution costs   /0/
   ALLCOSTS   total of all costs                /0/
  ;

  ACOSTS   = SUM((I,J,P)$ASSFLOW(I,J,P),  SP.L(I,J,P)*ASSCOST(I,J));
  ICOSTS   = SUM((I,P,II,PP,IP)$INTFLOW(I,P,II,PP,IP),
             INT.L(I,P,II,PP,IP)*INTCOST(I,II,IP));
  PCOSTS   = SUM((I,P)$(ACT48(I,P) + ACTIMP(I,P)), PROCOST(I,P)*QPROC.L(I,P));
  DCOSTS   = SUM((I,J,P)$DISTFLOW(I,J,P), PD.L(I,J,P)*DISTCOST(I,J,P));
  ALLCOSTS = ACOSTS + RCOSTS + ICOSTS + PCOSTS + DCOSTS;

DISPLAY
ACOSTS,  RCOSTS,  ICOSTS,  PCOSTS,  DCOSTS,  ALLCOSTS;
DISPLAY  OBJ.L;
$offtext
