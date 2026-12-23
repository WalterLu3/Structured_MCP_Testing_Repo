*! title: LCP on a square grid from Dai and Li with unit off-diagonal coefficients
*! source: MCPLIB, public/daili1
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/daili1.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The size option nbar is renamed --dimension, the repository's name for a size.
* Option --dimension (default 10): grid size (the grid is dimension by dimension)
$if not set dimension $set dimension 10
$ontext
Model from Preconditioned two-step accelerated modulus-based Gauss-Seidel method for
linear complementarity problems: Ping-Fan Dai and Jicheng Li
$offtext
option limrow = 100, limcol = 0;

set nbar / 1*%dimension% /;

alias(i,j,nbar);

positive variables x(i,j);
equations eqx(i,j);

eqx(i,j)..
  -x(i,j-1) + 8*x(i,j) - x(i,j+1) - x(i+1,j) - x(i+2,j)
  + power(-1,(i.val-1)*%dimension%+j.val) =g= 0;

model lcp /eqx.x/;

x.l(i,j) = 1;
solve lcp using mcp;