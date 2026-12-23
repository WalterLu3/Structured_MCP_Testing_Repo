*! title: American put option in log-price variables with Cox and Leland models
*! source: MCPLIB, finance3
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of finance3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The 2 models are instances. Each is solved by backward time stepping: every
* time step's MCP takes its data from the step before, and the last step is the instance.
* Instances, selected with --run (default 1):
*   run=1  cox
*   run=2  leland
$if not set run $set run 1
$eolcom !
$offsymlist offsymxref offuellist offuelxref
option limrow = 0;
option limcol = 0;
option solprint = on;

! Models of American put options
!    Use backward time stepping

! The boundary conditions are
!    V(X,endT) = Lval(X,endT) for all X
!    V(0,t) = E for all t
!    V(X,t) -> 0 as X -> infty, for all t

!!!!!
! First set up the mesh
!!!!!

$setglobal numX  150		! Number of points in X
$setglobal numT   10		! Number of points in T
$setglobal begX -10.0		! Beginning value of X
$setglobal endX  10.0		! Ending value of X
$setglobal endT   1.0 		! Ending value of T

set X / 0*%numX%/;		! Point in X
set T / 0*%numT%/;		! Point in T
set XX(X);			! X points not including boundary
set TT(T);			! T points not including boundary

XX(X) = yes$((ord(X) > 1) and (ord(X) < card(X)));
TT(T) = yes$(ord(T) < card(T));

!!!!!
! Set up the values on the points of the mesh
!!!!!

scalar dX;			! Change in X
scalar dT;			! Change in T

dX = (%endX%  - (%begX%)) / %numX%;
dT = (%endT% / %numT%);

parameter Xval(X);		! X value of at mesh point
parameter Tval(T);		! T value at mesh point

Xval(X)   = (ord(X) - 1)*dX + (%begX%);	! Calculate X values
Tval(T)   = (ord(T) - 1)*dT;		! Calculate T values

!!!!!
! Problem specific declarations
!!!!!

scalar rate   / 0.04 /;		! Interest rate (r)
scalar sigma  / 0.40 /;		! Volatility (sigma)
scalar alpha  / 2.00 /;		! Elasticity (alpha)
scalar delta  / 0.01 /;		! Dividend rate (D0)
scalar strike / 10.0 /;		! Xtrike price (E)

parameter payoff(X);		! Payoff value at mesh points

payoff(X) = max(1 - exp(Xval(X)), 0);

!!!!!
! Function coefficients
!!!!!

parameter a, b, c, d, Vold(X), Vall(X,T);

a = -2*rate / sqr(sigma);
b = 1;
c = (rate - delta)*sqr(sigma)/2 - 1;
d = 1;

!!!!!
! Declare the variables and boundary conditions
!!!!!

variable V(X);

V.lo(X) = payoff(X);

V.fx(X)$(ord(X) = 1) = V.lo(X);
V.fx(X)$(ord(X) = card(X)) = 0;

variable dvdt(X), dvds(X), d2vds2(X);
variable trans(X);

equation pde_def(X);

!!!!!
! Define the partial differential equation
!!!!!

pde_def(XX(X))..
    trans(X) =g= 
        a * V(X) +
        b * dvdt(X) +
        c * dvds(X) +
        d * d2vds2(X);

!!!!!
! Define the finite difference approximations to use
!!!!!

scalar theta_s / 0.5 /;
scalar theta_t / 1.0 /;
scalar beta_s  / 0.5 /;
scalar beta_t  / 1.0 /;

equation dvdt_def(X), dvds_def(X), d2vds2_def(X);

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
!   Xmax is specified on boundary
!   Xzer is specified on boundary
!   Tmax is specified on boundary
!   Tzer is not specified (use forward difference in this case)
 
dvdt_def(XX(X))..
    dvdt(X) =e= 
        (1/dt*
         ((    theta_t)*((       beta_t)*Vold(X) +
                         ( 1 - 2*beta_t)*V(X)) +
          (1 - theta_t)*((       beta_t)*Vold(X+1) +
                         ( 1 - 2*beta_t)*V(X+1))));

dvds_def(XX(X))..
    dvds(X) =e= 
        (1/dX*
         ((    theta_s)*((       beta_s)*V(X+1) +
                         ( 1 - 2*beta_s)*V(X) +
                         (-1 +   beta_s)*V(X-1)) +
          (1 - theta_s)*((       beta_s)*Vold(X+1) +
                         ( 1 - 2*beta_s)*Vold(X) +
                         (-1 +   beta_s)*Vold(X-1))));

d2vds2_def(XX(X))..
    d2vds2(X) =e=
        (1/sqr(dX)*
         ((    theta_s)*(V(X+1)   - 2*V(X)   + V(X-1)) +
          (1 - theta_s)*(Vold(X+1) - 2*Vold(X) + Vold(X-1))));

!!!!!
! Model of transaction costs
!!!!!

!!!!!
! Cox model - no transaction costs
!!!!!
 
equation trans_cox(X);

trans_cox(XX(X))..
    trans(X) =e= 0;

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

parameter lf1, lf2(X);	! Evaluations of transaction function

lf1 = l1 / sigma / dT;
lf2(X) = (l2 + l3*strike*exp(Xval(X)))*sqrt(2 / (3.14159 * dT))*exp(-Xval(X));

positive variable ud2vds2(X);
variable ad2vds2(X);

equation ud2_def(X), ad2_def(X);
equation trans_lel(X);

ud2_def(XX(X))..
    dvds(X) - d2vds2(X) + ud2vds2(X) =g= 0;

ad2_def(XX(X))..
    ad2vds2(X) =e= dvds(X) - d2vds2(X) + 2*ud2vds2(X);

trans_lel(XX(X))..
    trans(X) =e= 2 / sigma / strike * (lf1 + lf2(X) * ad2vds2(X));

model leland /pde_def.V, 
              dvdt_def.dvdt, dvds_def.dvds, d2vds2_def.d2vds2,
	      ud2_def.ud2vds2, ad2_def.ad2vds2,
              trans_lel.trans /;

* This is the backward time step scheme
*   beta_t should be 1.0  - forward differences

$ifThen %run% == 1
Vold(X) = payoff(X);
loop(TT(T),
    solve cox using mcp;
    Vold(XX) = V.l(XX);
);

$elseIf %run% == 2
Vold(X) = payoff(X);
loop(TT(T),
    solve leland using mcp;
    Vold(XX) = V.l(XX);
);

$else
$abort --run must be between 1 and 2
$endIf
