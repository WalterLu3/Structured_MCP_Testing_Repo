*! title: Spedicato and Huang example as spedicato3, with the sum of x a free variable
*! source: MCPLIB, public/spedicato3a
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/spedicato3a.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The size option n is renamed --dimension, the repository's name for a size.
* Option --dimension (default 50): number of variables
$if not set dimension $set dimension 50
$ontext
Example found in:
Numerical experience with newton-like methods for nonlinear algebraic systems
	Spedicato, E. ; Huang, Z.
Computing, 1997, Vol.58(1), pp.69-89

Nondegenerate soln is xs.

$offtext

set i /1*%dimension%/;
parameter xs(i);
xs(i) = mod(i.ord-1,2);
* display xs;

option limrow=0, limcol=0

alias (i,j);

$macro f(y,yt,i) ((-(%dimension%+1) + y(i))$(i.ord < %dimension%) + (-1)$(i.ord eq %dimension%) + yt)

positive variable x(i);
variable xtot;

equation fdef(i), totdef;

fdef(i)..
  f(x,xtot,i) - f(xs,sum(j,xs(j)),i) + 1$mod(i.ord,2)
  =g= 0;

totdef..
 xtot =e= sum(i, x(i));

model ahn /fdef.x, totdef.xtot/;

x.l(i) = 0.0;
xtot.l = 0;
solve ahn using mcp;
