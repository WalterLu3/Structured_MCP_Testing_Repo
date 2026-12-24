*! title: Blue-Red force structure game by the Bayesian scoring method
*! source: MCPLIB, forcebsm-new
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of forcebsm-new.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michael Ferris's revision of forcebsm.gms, written so that the skew-symmetric structure is right (see the comments below for the game).
* Solver limits commented out.
* forcebsm.gms 
* This is for Bayesian scoring method.
* We are considering following game.
*                     ------------------------
*                   /p(1,1)=.4                \ p(1,2)=.6
*                  /                           \
*          R1              R2                    R1            R2
*    +---------------+---------------+      +---------------+---------------+
* B1 | \phi_{1111}^k | \phi_{1112}^k |  B1  | \phi_{1211}^k | \phi_{1212}^k |
*    +---------------+---------------+      +---------------+---------------+
* B2 | \phi_{1121}^k | \phi_{1122}^k |  B2  | \phi_{1221}^k | \phi_{1222}^k |
*    +---------------+---------------+      +---------------+---------------+
*              (c1=1, c2=1)                          (c1=1, c2=2)
* where \phi_{pqij}^k is a payoff function for k, k in { Blue, Red}
* and p(c1,c2) is a objective joint probability.

* Input data 
*	Attrition matrix: A^{BR}, A^{RB} for each Bi,Rja at (c1,c2).
*       Force structure:       Bi, Bj
*       Bounded polyhedral convex sets: 
*	   Variable constraints: Ao x <= vb0,
*	   Systems' upper bound constraints: A1 x <= vb1,
*	   Cost constraints: A2 x <= vb2.
*           
* Output : forcebsm.lst 

set pl player /blue, red/
    sb blue strategy /b1, b2/
    sr red strategy /r1, r2/
    type /1, 2/
    c1 player type set for Blue /1/
    c2 player type set for Red /1,2/
    sys total systems /bs1*bs2,rs1*rs2/
    i index of variables /bf2, kr, bs1*bs2, rf2, kb, rs1*rs2/
    bns blue normalized strategy /1,2/
    rns Red normalized strategy /1,2,3,4/
    nind(c1,sb,c2,sr,c1,c2,sb,sr) normalized index 
      / 1.b1.1.r1.(1.1.b1.r1, 1.2.b1.r1)
	1.b1.1.r2.(1.1.b1.r1, 1.2.b1.r2)
	1.b1.2.r1.(1.1.b1.r2, 1.2.b1.r1)
	1.b1.2.r2.(1.1.b1.r2, 1.2.b1.r2)
	1.b2.1.r1.(1.1.b2.r1, 1.2.b2.r1)
	1.b2.1.r2.(1.1.b2.r1, 1.2.b2.r2)
	1.b2.2.r1.(1.1.b2.r2, 1.2.b2.r1)
	1.b2.2.r2.(1.1.b2.r2, 1.2.b2.r2)
      /
    bf(i) blue force types /bf2/
    kred(i) /kr/
    bs(i) blue systems /bs1*bs2/
    rf(i) red force types /rf2/
    kblue(i) /kb/
    rs(i) red systems /rs1*rs2/
    ;
alias(i,j);
alias(i,ii);
alias(c1,c3);
alias(c2,c4);
alias(sb,sb1);
alias(sr,sr1);
scalar nbf number of blue force /2/;

 
table ABR(c1,c2,sb,sr,i,j) Blue's force type kills Red systems
                        rs1  rs2  
  1.1.b1.(r1,r2).bf2    .8   .4   
  1.1.b2.(r1,r2).bf2    .9   .3   
  1.2.b1.(r1,r2).bf2    .9   .8   
  1.2.b2.(r1,r2).bf2    1    .7    ;

table ARB(c1,c2,sb,sr,i,j) Red's force type kills Blue systems
                        bs1  bs2  
  1.1.(b1,b2).r1.rf2    .6   .1   
  1.1.(b1,b2).r2.rf2    .4   .1   
  1.2.(b1,b2).r1.rf2    .5   .1   
  1.2.(b1,b2).r2.rf2    .3   .2   
;
table b(sb,i,j) Blue force structures
             bs1   bs2  
  b1.bf2     1      4
  b2.bf2     4      1
;
table r(sr,i,j) Red force structures
	     rs1   rs2   
  r1.rf2     4     1     
  r2.rf2     1     4     
;
table A0(c1,c2,sb,sr,i,j) variable constraints
                                   bf2 bs1 bs2      rf2
(1.1,1.2).(b1,b2).(r1,r2).bf2      -1
(1.1,1.2).(b1,b2).(r1,r2).kr       -1
(1.1,1.2).(b1,b2).(r1,r2).bs1          -1
(1.1,1.2).(b1,b2).(r1,r2).bs2              -1
(1.1,1.2).(b1,b2).(r1,r2).rf2                        -1
(1.1,1.2).(b1,b2).(r1,r2).kb                         -1
+                     
                               rs1 rs2
(1.1,1.2).(b1,b2).(r1,r2).rs1  -1
(1.1,1.2).(b1,b2).(r1,r2).rs2      -1
;
parameter vb0(c1,c2,sb,sr,j);
vb0(c1,c2,sb,sr,"kr") = -.01;
vb0(c1,c2,sb,sr,"kb") = -.01;

table A1(c1,c2,sb,sr,sys,j) constraints of the number of systems
                             bf2             rf2
(1.1,1.2).b1.(r1,r2).bs1      1
(1.1,1.2).b1.(r1,r2).bs2      4 
(1.1,1.2).b2.(r1,r2).bs1      4 
(1.1,1.2).b2.(r1,r2).bs2      1 
(1.1,1.2).(b1,b2).r1.rs1                      4
(1.1,1.2).(b1,b2).r1.rs2                      1 
(1.1,1.2).(b1,b2).r2.rs1                      1
(1.1,1.2).(b1,b2).r2.rs2                      4 
;
parameter vb1(c1,c2,sb,sr,sys) upper bounds of the number of systems
/(1.1,1.2).(b1,b2).(r1,r2).bs1  20
 (1.1,1.2).(b1,b2).(r1,r2).bs2  30
 (1.1,1.2).(b1,b2).(r1,r2).rs1  20
 (1.1,1.2).(b1,b2).(r1,r2).rs2  40
/ ;
table A2(c1,c2,sb,sr,pl,j) cost constraints
                                bf2  
 (1.1,1.2).b1.(r1,r2).blue      2.5
 (1.1,1.2).b2.(r1,r2).blue      2.0
 +
                                     rf2
 (1.1,1.2).(b1,b2).r1.red            1.8
 (1.1,1.2).(b1,b2).r2.red            1.6
;
parameter vb2(c1,c2,sb,sr,pl) cost upper bounds
 /(1.1,1.2).b1.(r1,r2).blue   50
  (1.1,1.2).b2.(r1,r2).blue   50
  (1.1,1.2).(b1,b2).r1.red    60 
  (1.1,1.2).(b1,b2).r2.red    60 /
 ;

table p(c1,c2) objective joint probability
       
        1     2 
   1    .4    .6     
   ;


variables
 x(c1,c2,sb,sr,i) variables for each combat scenario
 zb(c1,sb)           Blue strategy variables
 zr(c2,sr)           Red strategy variables
 u(c1,c2,sb,sr,i) Dual variables for A0 x <= vb0
 v(c1,c2,sb,sr,sys) Dual variables for A1 x <= vb1
 w(c1,c2,sb,sr,pl) Dual variables for A2 x <= vb2
 alpha(pl)         value for players 
 ;
 positive variables u,v,w,zb,zr;

* For each player type s=(c1, c2), Blue strategy sb, and Red strategy sr, 
* H1(z_ssbsr) =
*   [  F(x_ssbsr) +A'_ssbsr u_ssbsr+A1'_ssbsr v_ssbsr +A2'_ssbsr w_ssbsr   ]
*   |  -A0_ssbsr x_ssbsr + vb0_ssbsr                                       |
*   |  -A1_ssbsr x_ssbsr +vb1_ssbsr                                        |
*   [  -A2_ssbsr x_ssbsr +vb2_ssbsr                                        ]  
* u_ssbsr, v_ssbsr, w-ssbsr  >=0 and z_ssbsr=(x_ssbsr,u_ssbsr,v_ssbsr,w_ssbsr).
*
* W_k(sb*,sr*)=sum((c1,c2), \phi(sb*,x_ssb*sr*,sr*,x_ssb*sr*)*p(c1,c2))
*              zb         zr           alpha(blue) alpha(red) 
*  F1(z)   = [            -W_B            e                         ]
*            [ -W_R'                                e               ]

*  F2(z)=    [ e'                                               -1     ]
*	     [      	         e'                                 -1 ]
*  z=(zb,zr,alpha)'
*
*  H2(z,ur)= [ F1(z)             ]
*            | F2(z)             |
* Thererfore,  MCP of DSA is
*  H= [ H1_111                              ]
*     |		 .                          |
*     |		  .                         |
*     [             H1_|c1||c2|||sb||sr|    ]
 equations
    con1(c1,c2,sb,sr,i) the first row of  H1
    con2(c1,c2,sb,sr,j) the second row of H1
    con3(c1,c2,sb,sr,sys) the third row of H1
    con4(c1,c2,sb,sr,pl) the fourth row of H1
    bcon1(c3,sb1) the first row of F1
    rcon1(c4,sr1) the second row of F1
    con(pl) the  second row of H2
 ;
   con1(c1,c2,sb,sr,i)..
      (  -sum(j$rs(j), abr(c1,c2,sb,sr,i,j)*x(c1,c2,sb,sr,j)) ) 
      $bf(i) +
      (  sum(ii$bs(ii), 
                 sum(j$bf(j), x(c1,c2,sb,sr,j) *b(sb,j,ii) ) 
                 * x(c1,c2,sb,sr,ii) ) -1  ) $kred(i) +
      ( - sum(j$bf(j), x(c1,c2,sb,sr,j)*b(sb,j,i) ) *
	 sum(ii$kred(ii), x(c1,c2,sb,sr,ii) )  +
	 sum(j$rf(j), 
	 arb(c1,c2,sb,sr,j,i)* x(c1,c2,sb,sr,j) ) ) $bs(i) +
      (  - sum( j$bs(j), 
		arb(c1,c2,sb,sr,i,j) * x(c1,c2,sb,sr,j) )  ) $rf(i) +
      (  sum(j$rs(j) , 
	         sum(ii$rf(ii), 
		 r(sr,ii,j)*x(c1,c2,sb,sr,ii) ) * x(c1,c2,sb,sr,j) ) -1  ) 
		 $kblue(i) +
      (  sum(j$bf(j), abr(c1,c2,sb,sr,j,i) * x(c1,c2,sb,sr,j) ) -
         sum(j$rf(j), x(c1,c2,sb,sr,j)*r(sr,j,i) ) *
	 sum(ii$kblue(ii), x(c1,c2,sb,sr,ii) )  ) $rs(i) +
       

      sum(j,A0(c1,c2,sb,sr,j,i)*u(c1,c2,sb,sr,j)) + sum(sys, 
      A1(c1,c2,sb,sr,sys,i)* v(c1,c2,sb,sr,sys) )
      + sum(pl, A2(c1,c2,sb,sr,pl,i) *w(c1,c2,sb,sr,pl))  =e= 0;

  con2(c1,c2,sb,sr,j)..
      -sum(I,A0(c1,c2,sb,sr,j,I)*x(c1,c2,sb,sr,I)) + vb0(c1,c2,sb,sr,j) =g= 0 ;
  con3(c1,c2,sb,sr,sys)..
  -sum(I, A1(c1,c2,sb,sr,sys,i)*x(c1,c2,sb,sr,i)) + vb1(c1,c2,sb,sr,sys)
  =g= 0;
  con4(c1,c2,sb,sr,pl)..
  -sum(i, A2(c1,c2,sb,sr,pl,i) * x(c1,c2,sb,sr,i) ) 
  +vb2(c1,c2,sb,sr,pl) =g= 0 ;

bcon1(c3,sb1).. 
      -sum((c4,sr1), sum((c1,c2,sb,sr)$nind(c3,sb1,c4,sr1,c1,c2,sb,sr), 
      x(c1,c2,sb,sr,"kb") *p(c1,c2)) *zr(c4,sr1)) +alpha("blue")
      =e=0;
rcon1(c4,sr1)..  
      -sum((c3,sb1), sum((c1,c2,sb,sr)$nind(c3,sb1,c4,sr1,c1,c2,sb,sr), 
      x(c1,c2,sb,sr,"kr")
      *p(c1,c2)) *zb(c3,sb1)) +alpha("red")
       =e= 0;
 con(pl).. 
       0 =e= ( sum((c1,sb), zb(c1,sb) ) -1 )
	$(ord(pl) eq 1) +
	(sum((c2,sr), zr(c2,sr)) -1 ) $(ord(pl) eq 2);

 model bg /con1.x, con2.u, con3.v, con4.w
  bcon1.zb, rcon1.zr, con.alpha/;

* starting  points
 x.l(c1,c2,sb,sr,j)=2;
 zb.l(c1,sb)=1;
 zr.l(c2,sr)=1;
 u.l(c1,c2,sb,sr,i)=0;
 v.l(c1,c2,sb,sr,sys)=0;
 w.l(c1,c2,sb,sr,pl)=0;
 alpha.l(pl)=1;
* [testing repository: commented out, a solver limit]
*  bg.iterlim=10000;
 solve bg using mcp;
 display x.l;
 display zb.l, zr.l;
 display alpha.l;

