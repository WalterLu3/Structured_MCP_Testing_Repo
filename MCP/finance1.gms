*! title: American put option with Cox, Leland and market transaction cost models
*! source: MCPLIB, finance1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of finance1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The 3 models are instances. Each is solved by backward time stepping: every
* time step's MCP takes its data from the step before, and the last step is the instance.
* Instances, selected with --run (default 1):
*   run=1  cox
*   run=2  leland
*   run=3  market
$if not set run $set run 1
$eolcom !
$offsymlist offsymxref offuellist offuelxref
option limrow = 0;
option limcol = 0;
option solprint = off;

! Models of American put options
!    Use backward time stepping

! The boundary conditions are
!    V(S,endT) = Lval(S,endT) for all S
!    V(0,t) = E for all t
!    V(S,t) -> 0 as S -> infty, for all t

!!!!!
! First set up the mesh
!!!!!

$setglobal numS 150		! Number of points in S
$setglobal numT  10		! Number of points in T
$setglobal endS 100.0		! Ending value of S
$setglobal endT  1.0 		! Ending value of T

set S / 0*%nums%/;		! Point in S
set T / 0*%numt%/;		! Point in T
set SS(S);			! S points not including boundary
set TT(T);			! T points not including boundary

SS(S) = yes$((ord(S) > 1) and (ord(S) < card(S)));
TT(T) = yes$(ord(T) < card(T));

!!!!!
! Set up the values on the points of the mesh
!!!!!

scalar dS;			! Change in S
scalar dT;			! Change in T

dS = (%endS% / %numS%);
dT = (%endT% / %numT%);

parameter Sval(S);		! S value of at mesh point
parameter Tval(T);		! T value at mesh point

Sval(S)   = (ord(S) - 1)*dS;	! Calculate S values
Tval(T)   = (ord(T) - 1)*dT;	! Calculate T values

!!!!!
! Problem specific declarations
!!!!!

scalar rate   / 0.04 /;		! Interest rate (r)
scalar sigma  / 0.40 /;		! Volatility (sigma)
scalar alpha  / 2.00 /;		! Elasticity (alpha)
scalar delta  / 0.01 /;		! Dividend rate (D0)
scalar strike / 10.0 /;		! Strike price (E)

parameter payoff(S);		! Payoff value at mesh points

payoff(S) = max(strike - Sval(S), 0);

!!!!!
! Function coefficients
!!!!!

parameter a(S), b(S), c(S), d(S), Vold(S), Vall(S,T);

a(S) = -rate;
b(S) = 1;
c(S) = rate*Sval(S) - delta*Sval(S);
d(S) = 0.5*sqr(sigma)*(Sval(S)**alpha);

!!!!!
! Declare the variables and boundary conditions
!!!!!

variable V(S);

V.lo(S) = payoff(S);
Vold(S) = payoff(S);

V.fx(S)$(ord(S) = 1) = strike;
V.fx(S)$(ord(S) = card(S)) = 0;

variable dvdt(S), dvds(S), d2vds2(S);
variable trans(S);

equation pde_def(S);

!!!!!
! Define the partial differential equation
!!!!!

pde_def(SS(S))..
    trans(S) =g= 
        a(S) * V(S) +
        b(S) * dvdt(S) +
        c(S) * dvds(S) +
        d(S) * d2vds2(S);

!!!!!
! Define the finite difference approximations to use
!!!!!

scalar theta_s / 0.5 /;
scalar theta_t / 1.0 /;
scalar beta_s  / 0.5 /;
scalar beta_t  / 1.0 /;

equation dvdt_def(S), dvds_def(S), d2vds2_def(S);

! First order term
!   beta  = 1.0 : forward difference
!   beta  = 0.5 : central difference
!   beta  = 0.0 : backward difference
!
!   theta = 1.0 : implicit method
!   theta = 0.5 : crank-nicholson
!   theta = 0.0 : explicit method
!
! Assume:
!   Smax is specified on boundary
!   Szer is specified on boundary
!   Tmax is specified on boundary
!   Tzer is not specified (use forward difference in this case)
 
dvdt_def(SS(S))..
    dvdt(S) =e= 
        (1/dt*
         ((    theta_t)*((       beta_t)*Vold(S) +
                         ( 1 - 2*beta_t)*V(S)) +
          (1 - theta_t)*((       beta_t)*Vold(S+1) +
                         ( 1 - 2*beta_t)*V(S+1))));

dvds_def(SS(S))..
    dvds(S) =e= 
        (1/ds*
         ((    theta_s)*((       beta_s)*V(S+1) +
                         ( 1 - 2*beta_s)*V(S) +
                         (-1 +   beta_s)*V(S-1)) +
          (1 - theta_s)*((       beta_s)*Vold(S+1) +
                         ( 1 - 2*beta_s)*Vold(S) +
                         (-1 +   beta_s)*Vold(S-1))));

d2vds2_def(SS(S))..
    d2vds2(S) =e=
        (1/sqr(dS)*
         ((    theta_s)*(V(S+1)   - 2*V(S)   + V(S-1)) +
          (1 - theta_s)*(Vold(S+1) - 2*Vold(S) + Vold(S-1))));

!!!!!
! Model of transaction costs
!!!!!

!!!!!
! Cox model - no transaction costs
!!!!!
 
equation trans_cox(S);

trans_cox(SS(S))..
    trans(S) =e= 0;

model cox /pde_def.V, 
           dvdt_def.dvdt, dvds_def.dvds, d2vds2_def.d2vds2,
	   trans_cox.trans /;

!!!!!
! Leland model - linear transaction costs
!    leland -
!        l1 = l2 = 0, alpha = 2, l3 >= 0
!    dewynn, whalley, wilmitt -
!        l1, l2, l3 >= 0, alpha = 2
!!!!!

scalar l1    /  0.01 /;		! Constants for the leland model
scalar l2    /  0.01 /;
scalar l3    /  0.05 /;

parameter lf1(S), lf2(S);	! Evaluations of transaction function

lf1(S) = l1;
lf2(S) = (l2 + l3*Sval(S))*sqrt(2*dT / 3.14159 )*sigma*Sval(S);

positive variable ud2vds2(S);
variable ad2vds2(S);

equation ud2_def(S), ad2_def(S);
equation trans_lel(S);

ud2_def(SS(S))..
    -d2vds2(S) + ud2vds2(S) =g= 0;

ad2_def(SS(S))..
    ad2vds2(S) =e= -d2vds2(S) + 2*ud2vds2(S);

trans_lel(SS(S))..
    dT*trans(S) =e= lf1(S) + lf2(S) * ad2vds2(S);

model leland /pde_def.V, 
              dvdt_def.dvdt, dvds_def.dvds, d2vds2_def.d2vds2,
	      ud2_def.ud2vds2, ad2_def.ad2vds2,
              trans_lel.trans /;

!!!!!
! Market practice model
!    dewynn, whalley, wilmitt -
!        m1, m2, m3 >= 0, alpha = 2
!!!!!

scalar m1    /  0.001 /;	! Constants for the market model
scalar m2    /  0.000 /;
scalar m3    /  0.001 /;
scalar epsil /  0.3 /;

parameter mf1(S), mf2(S);	! Evaluations of transaction function
mf1(SS) = sqr(sigma)*(Sval(SS)*Sval(SS)*Sval(SS)*Sval(SS))/epsil;
mf2(SS) = m1 + (m2 + m3*Sval(SS))*sqrt(epsil)/Sval(SS);

equation trans_mar(S);

trans_mar(SS(S))..
    trans(S) =e= mf1(S) * mf2(S) * (d2vds2(S)*d2vds2(S));

model market /pde_def.V, 
              dvdt_def.dvdt, dvds_def.dvds, d2vds2_def.d2vds2,
	      trans_mar.trans /;

!!!!!
! Now solve the models
!!!!!

$ifThen %run% == 1
Vold(S) = payoff(S);
loop(TT(T),
    solve cox using mcp;
    Vold(SS) = V.l(SS);
);

$elseIf %run% == 2
Vold(S) = payoff(S);
loop(TT(T),
    solve leland using mcp;
    Vold(SS) = V.l(SS);
);

$elseIf %run% == 3
Vold(S) = payoff(S);
loop(TT(T),
    solve market using mcp;
    Vold(SS) = V.l(SS);
);
$else
$abort --run must be between 1 and 3
$endIf
