*! title: LCP from an example of Spedicato and Huang with a nondegenerate solution
*! source: MCPLIB, public/spedicato3
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of mcplib2/public/spedicato3.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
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

$macro f(y,i) ((-(%dimension%+1) + y(i) + sum(j, y(j)))$(i.ord < %dimension%) + (-1 + sum(j, y(j)))$(i.ord eq %dimension%))

positive variable x(i);

equation fdef(i);

fdef(i)..
  f(x,i) - f(xs,i) + 1$mod(i.ord,2)
  =g= 0;

model ahn /fdef.x/;

x.l(i) = 0.0;
solve ahn using mcp;


