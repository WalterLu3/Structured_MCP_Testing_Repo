*! title: Pollution abatement and innovation with a knowledge stock, 200 periods (Pizer)
*! source: MCPLIB, pizer
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of pizer.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Pizer (the first comment below).
* The loop over the three models stops at the one selected by --run; the models before it
* are solved first, as in MCPLIB, since each starts from the one before. For model 3 the
* first 100 periods are solved first, as in MCPLIB, to start the full problem.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  no abatement, no innovation
*   run=2  abatement after 10 years
*   run=3  innovation now
$if not set run $set run 1
$ifE (%run%<1)or(%run%>3) $abort --run must be between 1 and 3
* Model from pizer.

* [testing repository: commented out, a solver limit]
* option iterlim=100000
* model:
*   abatement costs=(1-K(t))^2*(c1*A(t)+c2/2*A(t)^2)
*   damage from pollution=d1*(E-A(t))
*   stock of knowledge at time t:  K(t)=K(t-1)+I(t)
*   cost of new knowledge=a1*I(t)+a2/2*I(t)^2
* goal:  minimize discounted sum of abatement costs, damage and new knowledge costs

SET T   /1*200/
    TLAST(T)
    TFIRST(T)
    FIRSTTEN(T);
ALIAS (T,TT);
SET V   /"A","K","I","PI","WP","W"/;
SET M   /"noact","abate","optimal"/;

    
TLAST(T)=(ORD(T) EQ CARD(T));
TFIRST(T)=(ORD(T) EQ 1);
FIRSTTEN(T)=(ORD(T) LT 11);

PARAMETER   
    beta        discount factor
    c1          marginal cost intercept
    c2          marginal cost slope                  
    d1          marginal damage intercept
    d2          marginal damage slope
    a1          marginal adjustment cost intercept
    a2          marginal adjustment cost slope
    K0          initial stock of knowledge (zero)
    emit        emissions
;

parameter results(T,V,M);
parameter EF final emission
          AF final abatement
          KF final kapital;
parameter test1;
    
beta=0.9;
c1=0;
c2=10;
d1=1;
d2=0;
emit=1;
K0=0;
a1=0.01;
a2=1000;

POSITIVE VARIABLES
    A(T)    abatement level
    I(T)    investment level
    PI(T)   marginal cost of investment
    K(T)    knowledge level
    PIF     marginal cost of investment in final period + one;
  
EQUATIONS
    AFOC(T)
    KFOC(T)
    IFOC(T)
    PIFOC(T)
    LAMFOC(T)
    TRANSA  transversality condition on abatement
    TRANSI
    ;

AFOC(T)..    sqr(1-K(T))*
                (c1+c2*A(T))=G=d1+d2*(emit-A(T));

IFOC(T)..    a1+a2*I(T)=G=PI(T);

KFOC(T)..    (PI(T)-beta*(PI(T+1)+PIF$TLAST(T)))=G=
  (1-K(T))*2*
  (c1*A(T)+c2/2*sqr(A(T)));

PIFOC(T)..   K(T-1)+k0$TFIRST(T)+I(T)=G=K(T);

TRANSI..    SUM(T$TLAST(T),PIF-PI(T))=G=0;

MODEL INNOVATE 
  /AFOC.A,KFOC.K,IFOC.I,PIFOC.PI,TRANSI.PIF/;

K.LO(T)=-1;
K.L(T)=K0;

parameter finrat
          lovalue
          hivalue;

LOOP(M$(ORD(M) LE %run%),

IF(ORD(M) EQ 1,
************************************
* no abatement/no innovation model *
************************************
A.FX(T)=0;
I.FX(T)=0;
* no abatement should have zero value for innovation
PI.L(T)=0; 
PIF.L=0;
ELSE IF(ORD(M) EQ 2,
*********************************
* abatement after 10 yrs model  *
*********************************
I.FX(T)=0;
K.L(T)=k0;
A.UP(T)$(ORD(T)>10)=1;
* guess solution (easy)
A.L(T)$(ORD(T)>10)=d1/c2;
PI.L(T)=2*
  (c1*A.L(T)+c2*A.L(T)*A.L(T)/2)/(1-beta);
PIF.L=PI.L("1");


ELSE IF(ORD(M) EQ 3,

*******************
* innovation now  *
*******************
I.UP(T)=INF;
* initial guess
I.L(T)$(ORD(T) LE 35 and ORD(T) GE 10)=1/25;
*I.L(T)=(1-.85)*.85**(ORD(T)-1);
K.L(TT)=SUM(T$(ORD(T) LE ORD(TT)),I.L(T));
pi.l(t)=a1+a2*I.L(T);
pif.l=SUM(T$(ORD(T) EQ CARD(T)),pi.l(T));

);););

IF(ORD(M) EQ 3,
  TLAST(T)=ORD(T) EQ 100;
  I.FX(T)$(ORD(T) GT 100)=0;
  PI.FX(T)$(ORD(T) GT 100)=0;
  K.FX(T)$(ORD(T) GT 100)=0;
  A.FX(T)$(ORD(T) GT 100)=0;
  SOLVE INNOVATE USING MCP;
  TLAST(T)=ORD(T) EQ 200;
  K.LO(T)=-1;K.UP(T)=INF;A.LO(T)=0;A.UP(T)=1;
  PI.LO(T)=0;PI.UP(T)=INF;I.LO(T)=0;I.UP(T)=INF;
  K.L(T)$(ORD(T) GT 100)=K.L("100");
  I.L(T)$(ORD(T) GT 100)=I.L("100");
  PI.L(T)$(ORD(T) GT 100)=PI.L("100");
  A.L(T)$(ORD(T) GT 100)=A.L("100");
  );
SOLVE INNOVATE USING MCP;

results(T,"A",M)=A.L(T);
results(T,"K",M)=K.L(T);
results(T,"I",M)=I.L(T);
results(T,"PI",M)=PI.L(T);
results(T,"WP",M)=(1-K.L(T))*(1-K.L(T))
                       *(c1*A.L(T)+c2/2*A.L(T)**2)
                       +d1*(emit-A.L(T))+d2/2*(emit-A.L(T))**2+
                       a1*I.L(T)+a2/2*I.L(T)**2;
results("1","W",M)=sum(T,
  -(beta**(ord(T)-1))*results(T,"WP",M));  
EF=sum(TLAST(T),emit-A.L(T));
AF=sum(TLAST(T),A.L(T));
KF=sum(TLAST(T),K.L(T));
results("2","W",M)=-beta**sum(tlast(T),ord(T))*
(
(1/(1-beta))*(1-KF)*(1-KF)*(c1*AF+c2/2*AF**2)+
d1*(EF)/(1-beta)/(1)+
 d2/2*(-EF**2)/
    ((-1+ beta)*(-1)*(-1)));
results("3","W",M)=results("1","W",M)+results("2","W",M);

finrat=SUM(T$(K.L(T) LT (1-SQRT(0.5))),1);
lovalue=SUM(T$(ORD(T) EQ finrat),K.L(T));
hivalue=SUM(T$(ORD(T) EQ (finrat+1)),K.L(T));
if(finrat lt CARD(T),
  finrat=finrat+(1-SQRT(0.5)-lovalue)/(hivalue-lovalue);
  );

results("5","W",M)=finrat;

);

FILE SOL /'results2.txt'/;
SOL.PW=255;
SOL.ND=6;
SOL.PC=4;
SOL.NW=0;
PUT SOL;
  LOOP(V,
    LOOP(M,
      PUT V.TL
      );
    );
    PUT /;
  LOOP(V,
    LOOP(M,
      PUT M.TL
      );
    );
    PUT /;
LOOP(T,
  LOOP(V,
    LOOP(M,
      PUT results(T,V,M)
      );
    );
    PUT /;
  );


