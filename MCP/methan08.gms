*! title: A Distillation Problem (methanol-8 data)
*! source: MCPLIB, methan08
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of methan08.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Solver limits commented out.
* ==>methan08.gms

$TITLE A Distillation Problem (methanol-8 data)
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

  Model of an n-stage distillation column;
  the stages i = 0 .. N-1 correspond to a reboiler,
  N - 2 plates, and a condenser, resp.
  Reference: More's "A collection of nonlinear model problems",
  Contributed by Roger Fletcher.
  Data: methanol-8

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% */

sets
pwr	/ 0 * 2 /,	/* powers of enthalpy eqns*/
P	/ 1 * 6 /,	/* number of plates (N-2) */
C	/ 1 * 2 /;	/* numb of components in mixture */

scalars
mbscale	/ 0.01 /,
hbscale / 0.000001 /,
K	/ 2 /,		/* feed between plates K/K+1 */
feedt	/ 89 /,	/* temperature of feed */
BB	/ 693.37 /,	/* amount taken from reboiler */
DD	/ 442.13 /,	/* amount taken from condenser */
q	/ 8386200 /,	/* heat rate applied to reboiler */
pinvB,
pinvT,
piB	/ 1210 /,	/* pressure in reboiler */
piT	/ 1140 /,	/* pressure in condenser */
tBinit	/ 120 /,
tTinit	/ 76 /,
vBinit	/ 886.37 /;

pinvB = 1 / piB;
pinvT = 1 / piT;


parameters
a(C) /
1	18.5751
2	18.3443 /,
b(C) /
1	-3632.649
2	-3841.2203 /,
cc(C) /
1	239.2
2	228. /,
alpha(C,pwr),
beta(C,pwr),
feedl(C) /
1	451.25
2	684.25 /,
feedv(C) /
1	0,
2	0 /,
pinv(P),
pi(P)	/		/* pressure in plates */
1	1200
2	1190
3	1180
4	1170
5	1160
6	1150 /,
tinit(P) /
1	110
2	100
3	88
4	86
5	84
6	80 /,
xBinit(C) /
1	.092
2	.908 /,
xinit(P,C),
xTinit(C) /
1	.8763
2	.1237 /,
vinit(P) /
1	910.01
2	922.52
3	926.45
4	935.56
5	952.83
6	975.73 /;

pinv(P) = 1 / pi(P);

table	alpha (C,pwr)
	0	1	2
1	0	15.97	.0422
2	0	18.1	0 ;

table	beta (C,pwr)
	0		1	2
1	9566.67		-1.59	.0422
2	10834.67	8.74	0

table xinit(P,C)
	1	2
1	.1819	.8181
2	.284	.716
3	.3051	.6949
4	.3566	.6434
5	.468	.532
6	.6579	.3421 ;

variables
tB,		/* temperature of reboiler */
t(P),		/* temperature of stage P */
tT,		/* temperature of condenser */
xB(C),		/* proportion of component C leaving reboiler */
x(P,C),		/* proportion of component C in l(P) */
xT(C),		/* proportion of component C leaving condenser */
vB,		/* amount of vapor leaving reboiler */
v(P);		/* amount of vapor going from stage P to P+1 */

t.lo(P) = 1;
tT.lo   = 1;
tB.lo   = 1;
v.lo(P) = 0.01;
vB.lo   = 0.01;

equations
psumB,		/* proportions sum to 1 */
psum(P),	/* "" */
psumT,		/* "" */
mbalB(C),	/* material balance constraints */
mbal(P,C),	/* "" */
mbalT(C),	/* "" */
hbalB,		/* heat balance constraints */
hbal(P);	/* "" */

psumB ..
	sum(C, pinvB * exp(a(C) + b(C)/(cc(C)+tB) ) * xB(C) )
	=e= 1;
psum(P) ..
	sum(C, pinv(P) * exp(a(C) + b(C)/(cc(C) + t(P)) ) * x(P,C) )
	=e= 1;
psumT ..
	sum(C, pinvT * exp(a(C) + b(C)/(cc(C)+tT) ) * xT(C) )
	=e= 1;


mbalB(C) ..
	(vB + BB) * x("1",C) * mbscale
	=e=
(	vB * pinvB * exp(a(C) + b(C)/(cc(C)+tB) ) * xB(C)
	+ BB * xB(C) ) * mbscale;
mbal(P,C) ..
(  v(P-1) * pinv(P-1) * exp(a(C) + b(C)/(cc(C)+t(P-1)) ) * x(P-1,C) +
   (vB * pinvB * exp(a(C) + b(C)/(cc(C)+tB) ) * xB(C))$(ord(P) eq 1) +
   ( (v(P) + BB)$(ord(P) lt K) + (V(P) - DD)$(ord(P) ge K) )
     * (x(P+1,C) + xT(C)$(ord(P) eq card(P)))
   + feedl(C)$(ord(P) eq K)
   + feedv(C)$(ord(P) eq K+1)
) * mbscale
   =e=
(  v(P) * pinv(P) * exp(a(C) + b(C)/(cc(C)+t(P)) ) * x(P,C)
   + ( (v(P-1) + BB)$(ord(P) le K)
      +(v(P-1) - DD)$(ord(P) gt K)
      + vB$(ord(P) eq 1)
     )
    * x(P,C)
) * mbscale ;

mbalT(C) ..
	xT(C)
	=e=
	sum(P$(ord(P) eq card(P)), 
	pinv(P) * exp(a(C) + b(C)/(cc(C)+t(P)) ) * x(P,C) );


hbalB ..
(  (vB + BB) * sum(C, x("1", C) * (alpha(C,"0") + alpha(C,"1")*t("1")
                   + alpha(C,"2")*t("1")*t("1")))
   + q
) * hbscale
   =e=
(  vB * pinvB * sum(C,
      exp(a(C) + b(C)/(cc(C)+tB)) * xB(C) *
      (beta(C,"0") + beta(C,"1")*tB + beta(C,"2")*tB*tB)
                     )
   + BB * sum(C, x("1", C) * (alpha(C,"0") + alpha(C,"1")*tB
		+ alpha(C,"2")*tB*tB))
) * hbscale ;
hbal(P) ..
(  v(P-1) * pinv(P-1) * sum(C,
      exp(a(C) + b(C)/(cc(C)+t(P-1))) * x(P-1,C) *
      (beta(C,"0") + beta(C,"1")*t(P-1) +
       beta(C,"2")*t(P-1)*t(P-1)
      )                      )
   + (vB * pinvB * sum(C,
      exp(a(C) + b(C)/(cc(C)+tB)) * xB(C) *
      (beta(C,"0") + beta(C,"1")*tB + beta(C,"2")*tB*tB)
                        ) )$(ord(P) eq 1)
   + ( (v(P) + BB)$(ord(P) lt K) + (v(P) - DD)$(ord(P) ge K) )
      * sum(C, x(P+1,C) * (alpha(C,"0") + alpha(C,"1")*t(P+1)
            + alpha(C,"2")*t(P+1)*t(P+1))
           + (xT(C) * (alpha(C,"0") + alpha(C,"1")*tT
              + alpha(C,"2")*tT*tT))$(ord(P) eq card(P))
          )
   + (sum(C, feedl(C) * (alpha(C,"0") + alpha(C,"1")*feedt
           + alpha(C,"2")*feedt*feedt)))$(ord(P) eq K)
   + (sum(C, feedv(C) * (beta(C,"0") + beta(C,"1")*feedt
           + beta(C,"2")*feedt*feedt)))$(ord(P) eq K+1)
) * hbscale
   =e=
(  v(P) * pinv(P) * sum(C,
      exp(a(C) + b(C)/(cc(C)+t(P))) * x(P,C) *
      (beta(C,"0") + beta(C,"1")*t(P) +
       beta(C,"2")*t(P)*t(P) )
                         )
   + ( (v(P-1) + BB)$(ord(P) le K)
      +(v(P-1) - DD)$(ord(P) gt K)
      + vB$(ord(P) eq 1)
     )
      * sum(C, x(P,C) * (alpha(C,"0") + alpha(C,"1")*t(P)
                        +alpha(C,"2")*t(P)*t(P))
         )
) * hbscale ;

model hydroc06	/ psumB.tB, psum.t, psumT.tT,
		  mbalB.xB, mbal.x, mbalT.xT,
		  hbalB.vB, hbal.v /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 10000;
* option reslim = 240;

t.l(P) = tinit(P);
tT.l   = tTinit;
tB.l   = tBinit;
x.l(P,C) = xinit(P,C);
xT.l(C)  = xTinit(C);
xB.l(C)  = xBinit(C);
v.l(P) = vinit(P);
vB.l   = vBinit;

solve hydroc06 using mcp;
