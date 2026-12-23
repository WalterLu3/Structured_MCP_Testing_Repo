*! title: Black-Scholes American put option, Crank-Nicolson steps as a sequence of LCPs
*! source: MCPLIB, public/blackscholes
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars
* Testing repository version of mcplib2/public/blackscholes.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* Each time step's LCP takes its data from the step before; the last step is the instance.
* The options m (grid size) and vmax (time steps) of the MCPLIB file are kept.
$ontext
Model from A general preconditioner for linear complementarity problem with an M-matrix:
Ping-Fan Dai and Jicheng Li. Li and Bai

Black Scholes American Put option

This is a partial differential variational inequality discretized via crank nicolson.
Details are in Section 4.6.1 of Seydel:tools

theta = 0 (explicit), 0.5 (Crank-Nicolson), 1 (backward difference)
delta could be 0 or 0.2, r could be 0.1 or 0.25
sigma could be 0.2 (low) or 0.4 (high)
T could be 0.5 (short) or 5 (long)

There is a plot of this output in Projects/Jupyter/matplotlib/
$offtext
option limrow = 0, limcol = 0, solprint=off;

$if not set m $set m 10
$eval mm1 %m%-1
$eval mm2 %m%-2
$if not set vmax $set vmax 40
set m / 0*%m% /;
set nu / 0*%vmax% /;

scalar
    r risk free interest rate /0.25/,
    delta dividend yield /0.2/,
    sigma volatility /0.2/,
    T maturity / 0.5 /,
    lb / -0.4 /,
    ub / 0.4 /,
    theta /0.5/,
    deltau, delx, lambda, q, qdelta, xm, taunu;

deltau = 0.5*sqr(sigma)*T/%vmax%;
delx = (ub-lb)/%m%;
lambda = deltau/sqr(delx);
q = 2*r/sqr(sigma);
qdelta = 2*(r-delta)/sqr(sigma);

parameter g(m,nu), b(m);

loop(m,
  xm = lb + m.val*delx;
  loop(nu,
    taunu = nu.val*deltau;
    g(m,nu) = exp{(taunu/4)*(sqr(q-1)+4*q)}*max{exp(xm*(qdelta-1)/2)-exp(xm*(qdelta+1)/2),0};
  );
);

parameter x(m,nu);
variables w(m);
equations eqx(m);

eqx(m)..
  -lambda*theta*w(m-1) + (1 + 2*lambda*theta)*w(m) - lambda*theta*w(m+1) - b(m)
  =g= 0;

model lcp /eqx.w/;

lcp.solvelink = 5;
x(m,'0') = g(m,'0');
w.l(m) = 1;

loop(nu$(nu.val lt %vmax%),
    w.lo(m) = g(m,nu+1);
    w.fx('0') = g('0',nu);
    w.fx('%m%') = g('%m%',nu);
    b(m) = x(m,nu) + lambda*theta*(x(m+1,nu)-2*x(m,nu)+x(m-1,nu));
    b('1') = x('1',nu) + lambda*(1-theta)*(x('2',nu)-2*x('1',nu)+g('0',nu))
        + lambda*theta*g('0',nu+1);
    b('%mm1%') = x('%mm1%',nu) + lambda*(1-theta)*(g('%m%',nu)-2*x('%mm1%',nu)+x('%mm2%',nu))
        + lambda*theta*g('%m%',nu+1);
    solve lcp using mcp;
    x(m,nu+1) = w.l(m);
);
* Put in placeholder '0's for surface plotting in Jupyter
x(m,nu) = max(eps,x(m,nu));
