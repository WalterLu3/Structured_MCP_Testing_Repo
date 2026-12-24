*! title: Bilevel example of Gauvin and Savard with a quadratic upper level
*! source: MPECLib (GAMS World), gauvin
*! reference: Savard, G, and Gauvin, J, The Steepest Descent for the Nonlinear Bilevel Programming Problem. Operation Research Letters 15 (1994), 265-272
* Testing repository version of misc2/gauvin.gms from MPECLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence).
* MPECLib instance: gauvin.
* Reference (MPECLib):
*   Savard, G, and Gauvin, J, The Steepest Descent for the Nonlinear Bilevel Programming Problem.
*     Operation Research Letters 15 (1994), 265-272.
* Unchanged apart from this header.
* -------------------------------------------------------
*
* MPEC example taken from Gauvin and Savard, "Working Paper G9037",
*  GERAD, Ecole Polytechnique de Montreal (1992) (first version).
*
*  Let Y(x) := { y | 0 <= y <= 20 - x }.
*  min  f(x,y) := x**2 + (y-10)**2
*  s.t.      0 <= x <= 15
*            y solves MCP((F(y) := 4(x + 2y - 30)), Y(x))
*
* We have modified the problem by adding a dual variable and
* incorporating the constraint y <= 20 - x into the MCP function F.
*
* -------------------------------------------------------

variables
  theta			'objective var',
  x			'design variable',
  y			'state variables',
  u			'duals in MCP to determine state vars';

equations
  objeq,
  Fy			'F(x,y) from original problem',
  Fu			'constraint on state vars';

objeq .. theta =e= sqr(x) + sqr(y-10);

Fy .. 4 * (x + 2*y - 30) + u =g= 0;
Fu .. 20 -x -y =g= 0;

model gauvin    / objeq, Fy.y, Fu.u /;

x.lo = 0;
x.up = 15;
x.l  = (x.up + x.lo) * .5;

y.lo = 0;

u.lo = 0;
u.l  = 1;

solve gauvin using mpec minimizing theta;
