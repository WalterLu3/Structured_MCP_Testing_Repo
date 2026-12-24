*! title: Blue-Red force structure game under uncertainty, dynamic scenario analysis
*! source: MCPLIB, forcedsa-new
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
* Testing repository version of forcedsa-new.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Michael Ferris's revision of forcedsa.gms, written so that the skew-symmetric structure is right (see the comments below for the game).
* Solver limits commented out.
* forcedsa.gms for dynamic scenario analysis 
* 70 variable-model
* Blue and Red forces try to decide their force structure under uncertainty.
* Blue has two types of force structures B1 and B2 and Red has two types of 
* force structures R1 and R2. We regard force structures as strategies in this 
* example.
* They have combat scenarios for future campaign and transition probability 
* from combat scenario to combat scenario.
* We consider three possible states state_0, state_1, and state_2 in this 
* example.
* And state 0 is a design stage.
* Also each force has rewards choosing its force structure
* at the design stage.

* Output: 
*         ofs: optimal force structure.
*         ofsvb, ofsvr: optimal force selection vector for blue and red.
*         ons : optimal number of systems.  

set pl player /blue, red/
    sb blue strategy /b1, b2/
    sr red strategy /r1, r2/
    state /state_1, state_2/
    sys total systems /bs1*bs2,rs1*rs2/
    i index of variables /bf2, kr, bs1*bs2, rf2, kb, rs1*rs2/
    bf(i) blue force types /bf2/
    kred(i) /kr/
    bs(i) blue systems /bs1*bs2/
    rf(i) red force types /rf2/
    kblue(i) /kb/
    rs(i) red systems /rs1*rs2/
    ;
alias(state,state1);
alias(i,j);
alias(i,ii);
scalar nbf number of blue force /2/;
scalar beta /.99999990/;
 
table ABR(state,sb,sr,i,j) Blue's force type kills Red systems
                            rs1  rs2  
  state_1.b1.(r1,r2).bf2    .8   .4   
  state_1.b2.(r1,r2).bf2    .9   .3   
  state_2.b1.(r1,r2).bf2    .9   .8   
  state_2.b2.(r1,r2).bf2    1    .7    ;

table ARB(state,sb,sr,i,j) Red's force type kills Blue systems
                            bs1  bs2  
  state_1.(b1,b2).r1.rf2    .6   .1   
  state_1.(b1,b2).r2.rf2    .4   .1   
  state_2.(b1,b2).r1.rf2    .5   .1   
  state_2.(b1,b2).r2.rf2    .3   .2   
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
table A0(state,sb,sr,i,j) variable constraints
                                           bf2 bs1 bs2      rf2
(state_1,state_2).(b1,b2).(r1,r2).bf2      -1
(state_1,state_2).(b1,b2).(r1,r2).kr       -1
(state_1,state_2).(b1,b2).(r1,r2).bs1          -1
(state_1,state_2).(b1,b2).(r1,r2).bs2              -1
(state_1,state_2).(b1,b2).(r1,r2).rf2                        -1
(state_1,state_2).(b1,b2).(r1,r2).kb                         -1
+                     
				       rs1 rs2
(state_1,state_2).(b1,b2).(r1,r2).rs1  -1
(state_1,state_2).(b1,b2).(r1,r2).rs2      -1
;
parameter vb0(state,sb,sr,j);
vb0(state,sb,sr,"kr") = -.01;
vb0(state,sb,sr,"kb") = -.01;

table A1(state,sb,sr,sys,j) constraints of the number of systems
                                      bf2             rf2
(state_1,state_2).b1.(r1,r2).bs1      1
(state_1,state_2).b1.(r1,r2).bs2      4 
(state_1,state_2).b2.(r1,r2).bs1      4 
(state_1,state_2).b2.(r1,r2).bs2      1 
(state_1,state_2).(b1,b2).r1.rs1                      4
(state_1,state_2).(b1,b2).r1.rs2                      1 
(state_1,state_2).(b1,b2).r2.rs1                      1
(state_1,state_2).(b1,b2).r2.rs2                      4 
;
parameter vb1(state,sb,sr,sys) upper bounds of the number of systems
/(state_1,state_2).(b1,b2).(r1,r2).bs1  20
 (state_1,state_2).(b1,b2).(r1,r2).bs2  30
 (state_1,state_2).(b1,b2).(r1,r2).rs1  20
 (state_1,state_2).(b1,b2).(r1,r2).rs2  40
/ ;
table A2(state,sb,sr,pl,j) cost constraints
			                bf2  
 (state_1,state_2).b1.(r1,r2).blue      2.5
 (state_1,state_2).b2.(r1,r2).blue      2.0
 +
                                             rf2
 (state_1,state_2).(b1,b2).r1.red            1.8
 (state_1,state_2).(b1,b2).r2.red            1.6
;
parameter vb2(state,sb,sr,pl) cost upper bounds
 /(state_1,state_2).b1.(r1,r2).blue   50
  (state_1,state_2).b2.(r1,r2).blue   50
  (state_1,state_2).(b1,b2).r1.red    60 
  (state_1,state_2).(b1,b2).r2.red    60 /
 ;

table Ab(sb,sr) Reward for Blue at  state 0
	 r1   r2
  b1     1    1
  b2     1.1  1.1
;
table Ar(sb,sr)  Reward for Red at state 0
        r1    r2
b1      2.1   2.2
b2      2.1   2.2
;
table pp(state,state1) PP is P'
	   state_1 state_2
 state_1    .7       .3
 state_2    .5       .5
 ;
 parameter ipp(state,state1) ipp is (I-beta* p');
 ipp(state,state)=1-beta*pp(state,state);
 parameter invipp(state,state1) invipp is an inverse of (I- beta* p');
 parameter temp(state,state1);
 temp("state_1","state_1")=ipp("state_2","state_2");
 temp("state_1","state_2")=-ipp("state_1","state_2");
 temp("state_2","state_1")=-ipp("state_2","state_1");
 temp("state_2","state_2")=ipp("state_1","state_1");
 invipp(state,state1)=temp(state,state1)/
   (ipp("state_1","state_1")*ipp("state_2","state_2")
    -ipp("state_1","state_2")*ipp("state_2","state_1"));
parameter eta(state,sb,sr) eta_s is q * (I - beta *p')^(-1) ;

table q(sb,sr,state) transition probability from state 0 to state i
           state_1 state_2
b1.r1       .5      .5
b1.r2       .4      .6
b2.r1       .7      .3
b2.r2       .3      .7 
;
eta(state1,sb,sr)=sum(state,q(sb,sr,state)*invipp(state,state1));
parameter ofsvb(i) optimal force selection vector for Blue;
parameter ofsvr(i) optimal force selection vector for Red;
parameter ofs(pl,i,j) optimal force structure;
parameter ons(pl,j) optimal number of systems;

variables
 x(state,sb,sr,i) variables for each combat scenario
 zb(sb)           Blue strategy variables
 zr(sr)           Red strategy variables
 u(state,sb,sr,i) Dual variables for A0 x <= vb0
 v(state,sb,sr,sys) Dual variables for A1 x <= vb1
 w(state,sb,sr,pl) Dual variables for A2 x <= vb2
 alpha(pl)         value for players 
 ub(sb)         Dual variables for Blue 
 ur(sr)         Dual variables for Red
 ;
 positive variables u,v,w,ub,ur;
* For each state s, Blue strategy sb, and Red strategy sr, 
* H1(z_ssbsr) =
*   [  F(x_ssbsr) +A'_ssbsr u_ssbsr+A1'_ssbsr v_ssbsr +A2'_ssbsr w_ssbsr   ]
*   |  -A0_ssbsr x_ssbsr + vb0_ssbsr                                       |
*   |  -A1_ssbsr x_ssbsr +vb1_ssbsr                                        |
*   [  -A2_ssbsr x_ssbsr +vb2_ssbsr                                        ]  
* u_ssbsr, v_ssbsr, w-ssbsr  >=0 and z_ssbsr=(x_ssbsr,u_ssbsr,v_ssbsr,w_ssbsr).
*
* At design state 0, beta discounted expected reward is 
*   \gamma^k_ssbsr= R^k 
*          +\beta* sum(s,q *eta_s \phi_s^k(B_sb,x^B_ssbsr,B_sr,x^R_ssbsr))

*              zb         zr           alpha(blue) alpha(red) 
*  F1(z)   = [            -\gamma^B        e                           ]
*            [ -\gamma^R'                              e               ]

*  F2(z)=    [ e'                                               -1     ]
*	     [      	         e'                                 -1 ]
*  z=(zb,zr,alpha)'
*
*  H2(z,ur)= [ F1(z)        - (ub,ur)'      ]
*            | F2(z)                        |
*            | I*z                          ]
* where (ub, ur) >= 0.
* Therefore,  MCP of DSA is
*  H= [ H1_111                              ]
*     |		 .                          |
*     |		  .                         |
*     |             H1_|state||sb||sr|      |
*     [                                 H2  ]
* 

 equations
    con1(state,sb,sr,i) the first row of  H1
    con2(state,sb,sr,j) the second row of H1
    con3(state,sb,sr,sys) the third row of H1
    con4(state,sb,sr,pl) the fourth row of H1
    con5(sb) the first row of F1
    con6(sr) the second row of F1
    con7(pl) the  second row of H2
    con8(sr) the fourth  row of H2
    con9(sb) the third row of H2
 ;
   con1(state,sb,sr,i)..
*   $statets(state,sb,sr)..
      (  -sum(j$rs(j), abr(state,sb,sr,i,j)*x(state,sb,sr,j)) ) 
      $bf(i) +
      (  sum(ii$bs(ii), 
                 sum(j$bf(j), x(state,sb,sr,j) *b(sb,j,ii) ) 
                 * x(state,sb,sr,ii) ) -1  ) $kred(i) +
      ( - sum(j$bf(j), x(state,sb,sr,j)*b(sb,j,i) ) *
	 sum(ii$kred(ii), x(state,sb,sr,ii) )  +
	 sum(j$rf(j), 
	 arb(state,sb,sr,j,i)* x(state,sb,sr,j) ) ) $bs(i) +
      (  - sum( j$bs(j), 
		arb(state,sb,sr,i,j) * x(state,sb,sr,j) )  ) $rf(i) +
      (  sum(j$rs(j) , 
	         sum(ii$rf(ii), 
		 r(sr,ii,j)*x(state,sb,sr,ii) ) * x(state,sb,sr,j) ) -1  ) 
		 $kblue(i) +
      (  sum(j$bf(j), abr(state,sb,sr,j,i) * x(state,sb,sr,j) ) -
         sum(j$rf(j), x(state,sb,sr,j)*r(sr,j,i) ) *
	 sum(ii$kblue(ii), x(state,sb,sr,ii) )  ) $rs(i) +
       

      sum(j,A0(state,sb,sr,j,i)*u(state,sb,sr,j)) + sum(sys, 
      A1(state,sb,sr,sys,i)* v(state,sb,sr,sys) )
      + sum(pl, A2(state,sb,sr,pl,i) *w(state,sb,sr,pl))  =e= 0;

  con2(state,sb,sr,j)..
      -sum(I,A0(state,sb,sr,j,I)*x(state,sb,sr,I)) + vb0(state,sb,sr,j) =g= 0 ;
  con3(state,sb,sr,sys)..
  -sum(I, A1(state,sb,sr,sys,i)*x(state,sb,sr,i)) + vb1(state,sb,sr,sys)
  =g= 0;
  con4(state,sb,sr,pl)..
  -sum(i, A2(state,sb,sr,pl,i) * x(state,sb,sr,i) ) 
  +vb2(state,sb,sr,pl) =g= 0 ;
con5(sb).. ( -sum(sr, Ab(sb,sr) + beta *
      (sum(state, eta(state,sb,sr) * x(state,sb,sr,
      "kb") )) * zr(sr) ) + alpha("blue") -ub(sb) )
      =e=0;
con6(sr)..  ( -sum(sb, Ar(sb,sr) + beta *

      (sum(state, eta(state,sb,sr) * x(state,sb,sr,
      "kr") )) * zb(sb) ) + alpha("red") -ur(sr) )
       =e= 0;
 con7(pl).. 
        0 =e= ( sum(sb, zb(sb) ) -1 )
	$(ord(pl) eq 1) +
	(sum(sr, zr(sr)) -1 ) $(ord(pl) eq 2);

 con8(sr).. zr(sr) =g= 0;
 con9(sb).. zb(sb) =g=0;
 model dsa /con1.x, con2.u, con3.v, con4.w
  con5.zb, con6.zr, con7.alpha, con8.ur, con9.ub/;

* starting  points
 x.l(state,sb,sr,j)=2;
 zb.l(sb)=0;
 zr.l(sr)=0;
 u.l(state,sb,sr,i)=0;
 v.l(state,sb,sr,sys)=0;
 w.l(state,sb,sr,pl)=0;
 alpha.l(pl)=1;
 ub.l(sb)=0;
 ur.l(sr)=0;
* [testing repository: commented out, a solver limit]
*  dsa.iterlim=10000;
 solve dsa using mcp;
 display x.l;
 display zb.l, zr.l;
 display alpha.l;
 ofs("blue",i,j)=sum(sb, b(sb,i,j)*zb.l(sb));
 ofs("red",i,j) =sum(sr, r(sr,i,j)*zr.l(sr));

ofsvb(i)$bf(i)=sum(sr, 
		   sum(sb, 
                     sum(state, q(sb,sr,state) *x.l(state,sb,sr,i))
		   *zb.l(sb))
                 *zr.l(sr));
ofsvr(i)$rf(i)=sum(sr, 
		   sum(sb, 
                     sum(state, q(sb,sr,state) *x.l(state,sb,sr,i))
		   *zb.l(sb))
                 *zr.l(sr));
ons("blue",j)=sum(i$bf(i), ofs("blue",i,j)*ofsvb(i));
ons("red",j)=sum(i$rf(i), ofs("red",i,j)*ofsvr(i));
display eta;
display ofs;
display ofsvb, ofsvr;
display ons;
