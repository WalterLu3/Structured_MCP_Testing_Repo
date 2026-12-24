*! title: American put option with a utility-based transaction cost model
*! source: MCPLIB, finance2
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of finance2.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: not recorded in the MCPLIB file.
* The utility model is solved by backward time stepping; the last step is the instance.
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

scalar rate   / 0.05 /;		! Interest rate (r)
scalar sigma  / 0.10 /;		! Volatility (sigma)
scalar alpha  / 2.00 /;		! Elasticity (alpha)
scalar delta  / 0.01 /;		! Dividend rate (D0)
scalar strike / 8.00 /;		! Strike price (E)

parameter payoff(S, T);		! Payoff value at mesh points
parameter dividend(S, T);	! Dividend function value at mesh points

payoff(S,T) = max(strike - Sval(S), 0);
dividend(S,T) = delta*Sval(S);

!!!!!
! Function coefficients
!!!!!

parameter a(S,T), b(S,T), c(S,T), d(S,T);

a(S,T) = -rate;
b(S,T) = 1;
c(S,T) = rate*Sval(S) - dividend(S, T);
d(S,T) = 0.5*sqr(sigma)*(Sval(S)**alpha);

!!!!!
! Declare the variables and boundary conditions
!!!!!

variable V(S, T);

V.lo(S,T) = payoff(S,T);

V.fx(S,T)$(ord(T) = card(T)) = payoff(S,T);
V.fx(S,T)$(ord(S) = 1) = strike;
V.fx(S,T)$(ord(S) = card(S)) = 0;

variable dvdt(S,T), dvds(S,T), d2vds2(S,T);
variable trans(S,T);

equation pde_def(S, T);

!!!!!
! Define the partial differential equation
!!!!!

pde_def(SS(S),TT(T))..
    trans(S,T) =g= 
        a(S,T) * V(S, T) +
        b(S,T) * dvdt(S,T) +
        c(S,T) * dvds(S,T) +
        d(S,T) * d2vds2(S,T);

!!!!!
! Define the finite difference approximations to use
!!!!!

scalar theta_s / 0.5 /;
scalar theta_t / 1.0 /;
scalar beta_s  / 0.5 /;
scalar beta_t  / 1.0 /;

equation dvdt_def(S,T), dvds_def(S,T), d2vds2_def(S,T);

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
 
dvdt_def(SS(S), TT(T))..
    dvdt(S, T) =e= 
        (1/dt*
         ((    theta_t)*((       beta_t)*V(S,   T+1) +
                         ( 1 - 2*beta_t)*V(S,   T) +
                         (-1 +   beta_t)*V(S,   T-1)) +
          (1 - theta_t)*((       beta_t)*V(S+1, T+1) +
                         ( 1 - 2*beta_t)*V(S+1, T) +
                         (-1 +   beta_t)*V(S+1, T-1))))$(ord(T) > 1) +
        (1/dt*
         ((    theta_t)*(V(S,   T+1) - V(S,   T)) +
          (1 - theta_t)*(V(S+1, T+1) - V(S+1, T))))$(ord(T) = 1);

dvds_def(SS(S), TT(T))..
    dvds(S, T) =e= 
        (1/ds*
         ((    theta_s)*((       beta_s)*V(S+1, T) +
                         ( 1 - 2*beta_s)*V(S,   T) +
                         (-1 +   beta_s)*V(S-1, T)) +
          (1 - theta_s)*((       beta_s)*V(S+1, T+1) +
                         ( 1 - 2*beta_s)*V(S,   T+1) +
                         (-1 +   beta_s)*V(S-1, T+1))));

d2vds2_def(SS(S), TT(T))..
    d2vds2(S, T) =e=
        (1/sqr(dS)*
         ((    theta_s)*(V(S+1, T)   - 2*V(S, T)   + V(S-1, T)) +
          (1 - theta_s)*(V(S+1, T+1) - 2*V(S, T+1) + V(S-1, T+1))));

!!!!!
! Model of transaction costs
!!!!!

!!!!!
! Utility maximization model
!    hodges, neuberger -
!        u1 >= 0, alpha = 2
!!!!!

scalar u1    / 0.05 /;		! Utility constants
scalar gamma / 1.00 /;
scalar mu    / 0.00 /;

parameter uf1(S,T), uf2(S,T), uf3(S,T);

uf1(S,T) = exp(-rate*(Tval(T)))/gamma;
uf2(S,T) = ((3*u1*sqr(gamma)*(Sval(S)**4)*(sigma**3))/
            (8*exp(-2*rate*(Tval(T)))))**(2/3);
uf3(SS(S),TT(T)) = exp(-rate*(Tval(T)))*(mu - rate)/
                   (gamma*sqr(Sval(S))*sqr(sigma));

positive variable uutil(S,T);
variable autil(S,T);

equation uutil_def(S,T), autil_def(S,T);
equation trans_uti(S,T);

uutil_def(SS(S), TT(T))..
    -d2vds2(S,T) + uf3(S,T) + uutil(S,T) =g= 0;

autil_def(SS(S), TT(T))..
    autil(S,T) =e= -d2vds2(S,T) + uf3(S,T) + 2*uutil(S,T);

trans_uti(SS(S), TT(T))..
    trans(S, T) =e= uf1(S,T)*uf2(S,T)*(autil(S,T)**(4/3));

model utility /pde_def.V, 
               dvdt_def.dvdt, dvds_def.dvds, d2vds2_def.d2vds2,
	       uutil_def.uutil, autil_def.autil,
               trans_uti.trans /;

!!!!!
! Now solve the models
!!!!!

* This is the backward time step scheme
*   beta_t should be 1.0  - forward differences

alias (T2, T);
set TT2(T);

TT2(T) = yes$(TT(T));

loop(TT2(T2),

    TT(T) = yes$(ord(T) = card(T2) - ord(T2));

    solve utility using mcp;

    V.fx(SS, TT) = V.l(SS, TT);

);

