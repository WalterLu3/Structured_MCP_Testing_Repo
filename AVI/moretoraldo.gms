*! title: Bound-constrained QP generator of More and Toraldo, as a complementarity problem
*! source: written for the testing repository, after More and Toraldo's generator
*! reference: More and Toraldo, Numerische Mathematik 55 (1989) 377-400
*! tags: scalable
$title Bound-constrained QP generator of More and Toraldo, as a complementarity problem
$onText
Generates a bound-constrained quadratic program, optionally with one linear equality
constraint,

    min  1/2 x'Hx - c'x   s.t.  l <= x <= u  (and q'x = b if linear = 1),

with a known stationary point xbar and chosen conditioning, degeneracy and active set,
and writes its first-order conditions as a complementarity problem:

    Hx - c - lam*q   perp   l <= x <= u,
    q'x - b          perp   lam free        (if linear = 1).

H, c, l, u, q, b and xbar are drawn at random (option seed). H = G D G', with
G = (I - 2 p3 p3')(I - 2 p2 p2')(I - 2 p1 p1') for random unit vectors p_k and
D = diag(d), d_i = 10^((i-1)/(n-1) * cond); a fraction negeig of the d_i is made
negative (H indefinite: xbar is then a stationary point, not necessarily a minimizer)
and a fraction zeroeig is set to 0 (never d_1 or d_n). xbar is uniform on [-1,1]^n.
Each variable is active at xbar with probability active; an active variable's
multiplier r_i = +-10^(-ndeg*mu_i) (mu_i the uniform number that made it active, sign
random), and with probability degvar it is degenerate instead (r_i = 0, at a random
bound). Then c = H xbar - r (- gamma*q, gamma uniform on [-1,1]), the bound at which
an active variable sits is set to xbar_i, and the other bounds are -1 and 1. The start
point is (l + u)/2, with a fraction start of the variables moved to a random bound.
When negeig = zeroeig = 0, H has condition number 10^cond and xbar is the unique solution.

Construction: J J More and G Toraldo, Algorithms for bound constrained quadratic
programming problems, Numerische Mathematik 55 (1989) 377-400; with H as in Y-H Dai and
R Fletcher, Projected Barzilai-Borwein methods for large-scale box-constrained
quadratic programming, Numerische Mathematik 100 (2005) 21-47; and the linear
constraint, zero and negative eigenvalues and start point as in D di Serafino,
G Toraldo, M Viola and J Barlow, A two-phase gradient method for quadratic programming
problems with a single linear constraint and bounds on the variables, SIAM Journal on
Optimization 28 (2018) 2809-2838 (their Matlab generator SLBQPgen, in P2GP). This file
follows the published construction; random numbers come from GAMS, so instances do not
reproduce theirs.

Options (all have defaults):
  --dimension=100  n, the number of variables
  --cond=4         log10 of the condition number of H
  --negeig=0       fraction of negative eigenvalues of H
  --zeroeig=0      fraction of zero eigenvalues of H
  --active=0.5     fraction of variables at a bound at xbar
  --degvar=0       fraction of the active variables that are degenerate (r_i = 0)
  --ndeg=1         near-degeneracy: active multipliers are 10^(-ndeg*mu), mu in (0,1)
  --linear=0       1 adds the linear equality constraint q'x = b
  --start=0        fraction of variables at a bound at the start point
  --seed=1         random seed
  --lifted=0       0: F uses H, which is dense (n^2 nonzeros); 1: F uses H = G D G'
                   through 6 auxiliary free variables (the scalars p_k'y of the
                   reflections) and their 6 equations, about 9n nonzeros. Both pose the
                   same problem in x; use lifted = 1 for large n.
$offText

$if not set dimension $set dimension 100
$if not set cond      $set cond 4
$if not set negeig    $set negeig 0
$if not set zeroeig   $set zeroeig 0
$if not set active    $set active 0.5
$if not set degvar    $set degvar 0
$if not set ndeg      $set ndeg 1
$if not set linear    $set linear 0
$if not set start     $set start 0
$if not set seed      $set seed 1
$if not set lifted    $set lifted 0
$ifE %dimension%<2 $abort 'dimension must be at least 2'

option seed = %seed%;

Set i 'variables' / 1*%dimension% /
    k 'Householder reflections' / 1*3 /;
Alias (i,j), (k,kk);

Parameter d(i)      'eigenvalues of H'
          p(k,i)    'unit vectors of the reflections'
          xbar(i)   'stationary point'
          r(i)      'multipliers of the bounds at xbar'
          mu(i)     'uniform draws choosing the active set'
          q(i)      'linear constraint coefficients'
          b         'linear constraint right-hand side'
          gamma     'multiplier of the linear constraint at xbar'
          c(i)      'linear term of the objective'
          l(i)      'lower bounds'
          u(i)      'upper bounds'
          tmp(i), act(i), deg(i), side(i);

* eigenvalues 10^((i-1)/(n-1)*cond), some made negative, some zero (never the first or last)
d(i) = 10**((ord(i) - 1)/(card(i) - 1)*%cond%);
tmp(i) = uniform(0,1);
d(i)$(tmp(i) <= %negeig%) = -d(i);
tmp(i) = uniform(0,1);
tmp(i)$(ord(i) = 1 or ord(i) = card(i)) = 1;
d(i)$(tmp(i) <= %zeroeig%) = 0;

p(k,i) = uniform(-1,1);
p(k,i) = p(k,i)/sqrt(sum(j, sqr(p(k,j))));

xbar(i) = uniform(-1,1);
q(i) = 0;
b = 0;
$ifThen %linear%==1
q(i) = uniform(-1,1);
b = sum(i, q(i)*xbar(i));
$endIf

* active set at xbar, multipliers, degenerate variables
mu(i) = uniform(0,1);
act(i) = 1$(mu(i) <= %active%);
r(i)$act(i) = 10**(-%ndeg%*mu(i));
deg(i) = 0;
tmp(i) = uniform(0,1);
deg(i)$(act(i) and tmp(i) < %degvar%) = 1;
r(i)$deg(i) = 0;
tmp(i) = uniform(0,1);
r(i)$(tmp(i) <= 0.5) = -r(i);

* H xbar through the reflections: G'x applies p3, p2, p1; G applies p1, p2, p3
Parameter s(k), t(k), vv(i), ww(i), hx(i);
vv(i) = xbar(i);
loop(k$(ord(k) = 3), s(k) = sum(i, p(k,i)*vv(i)); vv(i) = vv(i) - 2*p(k,i)*s(k));
loop(k$(ord(k) = 2), s(k) = sum(i, p(k,i)*vv(i)); vv(i) = vv(i) - 2*p(k,i)*s(k));
loop(k$(ord(k) = 1), s(k) = sum(i, p(k,i)*vv(i)); vv(i) = vv(i) - 2*p(k,i)*s(k));
ww(i) = d(i)*vv(i);
loop(k, t(k) = sum(i, p(k,i)*ww(i)); ww(i) = ww(i) - 2*p(k,i)*t(k));
hx(i) = ww(i);

gamma = 0;
$ifThen %linear%==1
while(gamma = 0, gamma = uniform(-1,1));
$endIf
c(i) = hx(i) - r(i) - gamma*q(i);

* bounds: an active variable sits at xbar on the side of its multiplier's sign
* (a degenerate one on a random side); the others are -1 and 1
side(i) = uniform(0,1);
l(i) = -1;
u(i) = 1;
l(i)$(act(i) and (r(i) > 0 or (deg(i) and side(i) < 0.5)))  = xbar(i);
u(i)$(act(i) and (r(i) < 0 or (deg(i) and side(i) >= 0.5))) = xbar(i);

Variable x(i) 'the QP variables'
         lam  'multiplier of the linear constraint';
x.lo(i) = l(i);
x.up(i) = u(i);

* start point: (l+u)/2, with a fraction start of the variables at a random bound
x.l(i) = (l(i) + u(i))/2;
tmp(i) = uniform(0,1);
side(i) = uniform(0,1);
x.l(i)$(tmp(i) <= %start% and side(i) <= 0.5) = l(i);
x.l(i)$(tmp(i) <= %start% and side(i) > 0.5)  = u(i);
lam.l = 0;

Equation F(i)  'gradient of the Lagrangian'
         lin   'linear equality constraint';

$ifThen %lifted%==1
* H x = G D G'x with scalars sv(k) = p_k'y (the reflections of G') and tv(k) (of G)
Parameter pp(k,kk)  'inner products of p_k and p_kk'
          pdp(k,kk) 'inner products of p_k and D p_kk';
pp(k,kk)  = sum(i, p(k,i)*p(kk,i));
pdp(k,kk) = sum(i, p(k,i)*d(i)*p(kk,i));
Variable sv(k), tv(k);
Equation defs(k) 'the reflections of G transpose, applied p3 first'
         deft(k) 'the reflections of G, applied p1 first';
defs(k).. sv(k) =e= sum(i, p(k,i)*x(i)) - 2*sum(kk$(ord(kk) > ord(k)), pp(k,kk)*sv(kk));
deft(k).. tv(k) =e= sum(i, p(k,i)*d(i)*x(i)) - 2*sum(kk, pdp(k,kk)*sv(kk))
                  - 2*sum(kk$(ord(kk) < ord(k)), pp(k,kk)*tv(kk));
F(i).. d(i)*(x(i) - 2*sum(k, p(k,i)*sv(k))) - 2*sum(k, p(k,i)*tv(k)) - c(i)
$if %linear%==1 - lam*q(i)
       =n= 0;
$else
* H formed explicitly: D, then each reflection applied on both sides
Parameter H(i,j), hp(i), php;
H(i,j) = d(i)$sameas(i,j);
loop(k,
   hp(i) = sum(j, H(i,j)*p(k,j));
   php = sum(i, p(k,i)*hp(i));
   H(i,j) = H(i,j) - 2*p(k,i)*hp(j) - 2*hp(i)*p(k,j) + 4*php*p(k,i)*p(k,j);
);
F(i).. sum(j, H(i,j)*x(j)) - c(i)
$if %linear%==1 - lam*q(i)
       =n= 0;
$endIf

lin.. sum(i, q(i)*x(i)) =e= b;

$ifThen %lifted%==1
$  ifThen %linear%==1
Model moretoraldo / F.x, lin.lam, defs.sv, deft.tv /;
$  else
Model moretoraldo / F.x, defs.sv, deft.tv /;
$  endIf
$else
$  ifThen %linear%==1
Model moretoraldo / F.x, lin.lam /;
$  else
Model moretoraldo / F.x /;
$  endIf
$endIf

solve moretoraldo using mcp;
