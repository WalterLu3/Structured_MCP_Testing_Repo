*! title: Two-country model of multinational firms with three trade scenarios
*! source: MCPLIB, multi-v1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! math-type: NCP
*! tags: fixed-vars
* Testing repository version of multi-v1.gms, multi-v2.gms and multi-v3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* Named multi_mcplib in the repository (multi is a LINLib model).
* MCPLIB's multi-v1, multi-v2 and multi-v3 are one model with three scenarios; they are its
* instances (the files differ only after the model is set up).
* Solver limits and option files are commented out.
* Instances, selected with --run (default 1):
*   run=1  high trade costs, similar countries (multi-v1)
*   run=2  zero trade costs (multi-v2)
*   run=3  country H with a comparative advantage in low-skilled labour (multi-v3)
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
* Model for multinationals

* There are 6 types of firms in the model, local, vertical multinationals, and 
* horizontal multinationals. 

PARAMETERS
 ENDOWHL                Endowment of labour in country H
 ENDOWFL                Endowment of labour in country F
 ENDOWHK                Endowment of capital in country H
 ENDOWFK               Endowment of capital in country F
 TCOST                 Transport cost
 CP                       Fix for vertical multinationals;

ENDOWHL = 180.;
ENDOWFL = 180.;
ENDOWHK = 20.;
ENDOWFK = 20.;
TCOST = 10000;
CP = 1.001;

$ONTEXT
$MODEL:MULTI

$SECTORS:
 YH      !REST OF THE ECONOMY, in country H uses both skilled and unskilled labour
 YF    !REST OF THE ECONOMY, Single plant in country f
 WH      !Welfare good in country H 
 WF  !Welfare good in country f
 XMH  !Production of final good in country H by a horizontal multinational 
 XMF       !Production of final good in country f by a horizontal multinational 
 XDH       !Headquarters services in country H 
 XDHH   !Production of X in H from single country firm or vertical multi. to H 
 XDHF        !Production of X in H from single country firm or verti. multi to F
 XDF !Headquarters services in country F 
 XDFH       !Production of final good in F from single country firm or vertical multi to H 
 XDFF    !Production of final good in F from single country firm or vertical multi to F
 NMH      !Number of horizontal multinational headquarters in country H
 NMF       !Number of horizontal multinational headquarters in country F
 NH        !Number of single country firm in H
 NF  !Number of single country firm in F
 NVF !Number of vertical multinational headquarters in country F
 NVH !Number of vertical multinational headquarters in country H
 
$COMMODITIES:
 PY            !Rest of the economy is a homo. good with no transport cost
 UTILH       UTILF   !Utility 
 PLH    PLF    !Unskilled labour
 PKH    PKF    !Skilled labour
 PXH     PXF     !Final good X in the two countries.
 PDH         !Headquarters services in H
 PDF         !Headquarters services in F
 PFCM                !Fixed cost for multinationals (chooses location of headquarter)
 PFCH   PFCF    !Fixed cost for single country firm 
 
$CONSUMERS:
 CONSH   CONSF  !Consumers
 ENTM         !Entry of horizontal multinational (headquarters in h or f)
 ENTH    ENTF        !Entry of single country firm or vertical multinationals 


$AUXILIARY:
 NMHT               !Fixes for div. by zero problems
 NMFT           !Fixes for div. by zero problems
 NHT            !Fixes for div. by zero problems
 NFT            !Fixes for div. by zero problems
 NVFT           !Fixes for div. by zero problems
 NVHT           !Fixes for div. by zero problems
 MARKMHH        !Markup for horizontal multinational's sales in country H
 MARKMHF       !Markup for horizontal multinational's sales in country F
 MARKDHH       !Markup for single country H firms' sales in country H
 MARKDHF  !Markup for single country H firms' sales in country F
 MARKDFH  !Markup for single country F firms' sales in country H
 MARKDFF  !Markup for single country F firms' sales in country F

* ====================================================
* The mark-up's are the market share divided by the price ela. The utility function is Cobb-Douglas
* so the price elasticity is 1. 
* There is only one type entrepreneurs for the multinationals. They decide what country to 
* locate the headquarters, by demanding headquarters' services from one of the countries.    
* ====================================================

$PROD:YH   s:3.0
 O:PY              Q:200.0
 I:PLH           Q:190.0
 I:PKH           Q:10.0

$PROD:YF   s:3.0
 O:PY             Q:200.0
 I:PLF           Q:190.0
 I:PKF           Q:10.0

* Local production for a horizontal multinational in H

$PROD:XMH
 O:PXH             Q:180      A:ENTM   N:MARKMHH
 I:PLH             Q:180

* Local production for a horizontal multinational in F

$PROD:XMF
 O:PXF              Q:180      A:ENTM   N:MARKMHF
 I:PLF             Q:180

* Design production in H

$PROD:XDH
 O:PDH            Q:180
 I:PLH             Q:180

* Production to the local market by local or vertical multinationals in H

$PROD:XDHH
 O:PXH          Q:180    A:ENTH   N:MARKDHH
 I:PDH               Q:180

* Production to export by local or vertical multinationals from H

$PROD:XDHF s:0.0
 O:PXF            Q:180    A:ENTH   N:MARKDHF
 I:PDH               Q:180
 I:PLH             Q:TCOST

* Design production in H

$PROD:XDF
 O:PDF          Q:180
 I:PLF             Q:180

* Production to the local market by local or vertical multinationals in F

$PROD:XDFH        s:0.0
 O:PXH             Q:180    A:ENTF   N:MARKDFH
 I:PDF               Q:180
 I:PLF             Q:TCOST

* Production to export by local or vertical multinationals from F

$PROD:XDFF 
 O:PXF               Q:180.    A:ENTF   N:MARKDFF
 I:PDF              Q:180.
               
* Fixed cost for horizontal multinationals with headquarter in H 
* and production in both countries. 

$PROD:NMH  s:0.0
 O:PFCM               
 I:PKH          Q:3.3
 I:PKF             Q:1.3
 I:PLH             Q:3
 I:PLF               Q:2.4

* Fixed cost for horizontal multinationals with headquarter in F 
* and production in both countries. 

$PROD:NMF  s:0.0
 O:PFCM    
 I:PKF     Q:3.3
 I:PKH        Q:1.3
 I:PLF     Q:3
 I:PLH       Q:2.4

* Fixed cost for local firm in H

$PROD:NH 
 O:PFCH           
 I:PLH     Q:3
 I:PKH    Q:3

* Fixed cost for local firm in F

$PROD:NF
 O:PFCF    
 I:PLF     Q:3
 I:PKF      Q:3

* Fixed cost for vertical multinationals with production in F and headquarter in H

$PROD:NVH
 O:PFCF    
 I:PKH     Q:(1.8*CP)
 I:PKF    Q:(1.2*CP)
 I:PLF     Q:(3*CP)

* Fixed cost for vertical multinationals with production in H and headquarter in F

$PROD:NVF  
 O:PFCH       
 I:PKF     Q:(1.8*CP)
 I:PKH     Q:(1.2*CP)
 I:PLH     Q:(3*CP)

* Welfare good in H

$PROD:WH   s:1.0
 O:UTILH  Q:400.
 I:PXH    Q:180.  P:(20/18)
 I:PY     Q:200.

* Welfare good in F

$PROD:WF   s:1.0
 O:UTILF  Q:400.
 I:PXF    Q:180.  P:(20/18)
 I:PY     Q:200.

$DEMAND:CONSH 
 D:UTILH              
 E:PLH     Q:(ENDOWHL)
 E:PKH     Q:(ENDOWHK)
 
$DEMAND:CONSF
 D:UTILF  
 E:PLF     Q:(ENDOWFL)
 E:PKF     Q:(ENDOWFK)
 
$DEMAND:ENTM
 D:PFCM

$DEMAND:ENTH
 D:PFCH

$DEMAND:ENTF
 D:PFCF

* Fixes for zeros 

$CONSTRAINT:NMHT
 NMHT =G= NMH;

$CONSTRAINT:NMFT
 NMFT =G= NMF;

$CONSTRAINT:NVFT
 NVFT =G= NVF;

$CONSTRAINT:NVHT
 NVHT =G= NVH;

$CONSTRAINT:NHT
 NHT =G= NH;

$CONSTRAINT:NFT
 NFT =G= NF;

* The mark-up for multinationals production of final goods in H is the market share for
* multinationals (xmh/(xmh+xdhh+xdfh) divided by the number of multinationals (nmht+nmft)
* The multinationals can have headquarter in both countries.

$CONSTRAINT:MARKMHH
 MARKMHH*(NMHT+NMFT)*(XMH + XDHH + XDFH) =G= XMH; 

$CONSTRAINT:MARKMHF
 MARKMHF*(NMHT+NMFT)*(XMF + XDHF + XDFF) =G= XMF; 

* The mark-up for single country firms are the market share (xdhh/(xmh+xdhh+xdfh)) divided by
* the number of single country firms (nht + nvf).

$CONSTRAINT:MARKDHH
 MARKDHH*(NHT+NVFT)*(XMH + XDHH + XDFH) =G= XDHH;

* The mark-up for single country firms export are: market share divided by the number of firms 
* exporting to foreign market

$CONSTRAINT:MARKDHF
 MARKDHF*(NHT+NVFT)*(XMF + XDHF + XDFF) =G= XDHF;

*

$CONSTRAINT:MARKDFH
 MARKDFH*(NFT+NVHT)*(XMH + XDHH + XDFH) =G= XDFH;

$CONSTRAINT:MARKDFF
 MARKDFF*(NFT+NVHT)*(XMF + XDHF + XDFF) =G= XDFF;

$OFFTEXT

$SYSINCLUDE mpsgeset MULTI


* [testing repository: commented out, a solver limit]
* MULTI.ITERLIM = 5000;

$ifThen %run% == 1
$INCLUDE MULTI.GEN

* When trading costs are high and the countries are similar horizontal multinationals 
* are profitable.

PY.FX = 1.0;
NVHT.L = 0;
NVFT.L = 0;
NFT.L = 0;
NHT.L = 0;
NMFT.L = 0.1;
NMHT.L = 0.1;

SOLVE MULTI USING MCP;

DISPLAY NH.L, NF.L, NMH.L, NMF.L, NVF.L, NVH.L;
$elseIf %run% == 2
* When trading cost are zero multinationals are no longer profitable. 

TCOST = 0;
PY.FX = 1.0;
NVH.L = 0;
NVF.L = 0;
NF.L = 0;
NH.L = 0;
NMF.L = 0;
NMH.L = 0;

$INCLUDE MULTI.GEN
   
SOLVE MULTI USING MCP;

DISPLAY NH.L, NF.L, NMH.L, NMF.L, NVH.L, NVF.L;
$elseIf %run% == 3
* When country H has a comparative advantage in low skilled vertical 
* multinationals are profitable

TCOST = 10;
PY.FX = 1.0;
NVH.L = 50;
NVF.L = 0;
NF.L = 0;
NH.L = 0;
NMF.L = 0;
NMH.L = 0;
ENDOWHL = 10*ENDOWHL;
ENDOWHK = .5*ENDOWHK;

$INCLUDE MULTI.GEN

SOLVE MULTI USING MCP;

DISPLAY NH.L, NF.L, NMH.L, NMF.L, NVH.L, NVF.L;
$endIf
