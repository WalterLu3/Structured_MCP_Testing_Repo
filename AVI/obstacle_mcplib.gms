*! title: An Obstacle Problem
*! source: MCPLIB, obstacle
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: fixed-vars, scalable
* Testing repository version of obstacle.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: Dembo and Tulowitzki's obstacle problems (see the comments below).
* Named obstacle_mcplib in the repository: the GAMS Model Library model obstacle is a
* different problem (force constants on a 12 by 12 grid).
* The solves are instances: the file runs as in MCPLIB up to the selected solve, skipping the solves before it, and stops after it.
* The grid size is the option --dimension; MCPLIB obst-ampl.gms is --dimension=3 --run=9.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  obstacle sin(3.2x)sin(3.3y) below, from the obstacle
*   run=2  the same, from 1
*   run=3  obstacles above and below (sin(9.2x)sin(9.3y)), from the lower one
*   run=4  the same, from the upper one
*   run=5  the same, from their midpoint
*   run=6  obstacles above and below (polynomial), from the lower one
*   run=7  the same, from the upper one
*   run=8  the same, from their midpoint
*   run=9  the second problem from max(0, lower obstacle), as in MCPLIB obst-ampl.gms
* Option --dimension (default 51): last grid index (the grid is 0..dimension in each direction)
$if not set run $set run 1
$if not set dimension $set dimension 51
$ifE (%run%<1)or(%run%>9) $abort --run must be between 1 and 9

*==>obstacle.gms

$TITLE An Obstacle Problem
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
   program to calculate the position of a membrane
   pushed up through a (rectangular) hole in a rigid plate;
   in addition, there are rigid obstacle(s) inside the hole
   (perhaps not at the same level as the plate).
   These obstacles can constrain the membrane from above
   or from below.
   The correct position of the membrane (the position
   of minimum energy) is determined by the minimization
   of a quadratic function of the membrane position,
   subject to the constraints imposed by the hole
   and the obstacle.  The MCP below arises from the
   optimality conditions for this QP.  Reference:

	Ciarlet, Philippe G.  The finite element method for 
	elliptic problems.  North-Holland, 1978.

   this gams file should write a data file (memb.dat)
   which can be used to view the computed membrane.
   If you have matlab and the file viewmemb.m,
   you can see the membrane quite easily.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% */

sets
I	/ 0 * %dimension% /,
J	/ 0 * %dimension% /;

scalars
xlo	/ 0 /,
xhi	/ 1 /,
ylo	/ 0 /,
yhi	/ 1 /,
dx,
dy,
c	/ 1 /;		/* force constant */

dx = (xhi - xlo) / (card(I)-1);
dy = (yhi - ylo) / (card(J)-1);

parameters
lb(I,J),
ub(I,J);

variables
v(I,J);		/* height of membrane */

equations
dv(I,J);

dv(I,J) ..
  (dy/dx) * (2*v(I,J) - v(I+1,J) - v(I-1,J))
+ (dx/dy) * (2*v(I,J) - v(I,J+1) - v(I,J-1))
=g=
c * dx * dy;

model obst	/ dv.v /;

option solprint = off;
option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 100000;
* option reslim = 36000;

/* begin problems from Dembo & Tulowitzki */
lb(I,J) = sin(3.2*(xlo + dx*(ord(I)-1)))
	* sin(3.3*(ylo + dy*(ord(J)-1)));
ub(I,J) = 2000;
/* the position v is fixed at zero on the boundary */
ub(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
ub(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
lb(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
lb(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
v.lo(I,J) = lb(I,J);
v.up(I,J) = ub(I,J);

v.l(I,J) = lb(I,J);
$if %run% == 1 solve obst using mcp;
$if %run% == 1 $exit

v.l(I,J) = 1;
$if %run% == 2 solve obst using mcp;
$if %run% == 2 $exit



lb(I,J) = power(sin(9.2*(xlo + dx*(ord(I)-1)))
	      * sin(9.3*(ylo + dy*(ord(J)-1))), 3);
ub(I,J) = power(sin(9.2*(xlo + dx*(ord(I)-1)))
	      * sin(9.3*(ylo + dy*(ord(J)-1))), 2)
	+ 0.02;
/* the position v is fixed at zero on the boundary */
ub(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
ub(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
lb(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
lb(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
v.lo(I,J) = lb(I,J);
v.up(I,J) = ub(I,J);

v.l(I,J) = lb(I,J);
$if %run% == 3 solve obst using mcp;
$if %run% == 3 $exit

v.l(I,J) = ub(I,J);
$if %run% == 4 solve obst using mcp;
$if %run% == 4 $exit

v.l(I,J) = (ub(I,J) + lb(I,J)) / 2;
$if %run% == 5 solve obst using mcp;
$if %run% == 5 $exit

file membrane / obst.dat /;

put membrane;

put card(I) / card(J) /;
loop (I,
    loop (J,
	put v.l(I,J):12:6 /;
	);
    put /;
);


lb(I,J) = power(16 * (xlo + dx*(ord(I)-1)) * (1 - (xlo + dx*(ord(I)-1)))
	      * (ylo + dy*(ord(J)-1)) * (1 - (ylo + dy*(ord(J)-1))),
	 3);
ub(I,J) = power(16 * (xlo + dx*(ord(I)-1)) * (1 - (xlo + dx*(ord(I)-1)))
	      * (ylo + dy*(ord(J)-1)) * (1 - (ylo + dy*(ord(J)-1))),
	 2) + 0.01;
/* the position v is fixed at zero on the boundary */
ub(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
ub(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
lb(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
lb(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
v.lo(I,J) = lb(I,J);
v.up(I,J) = ub(I,J);

v.l(I,J) = lb(I,J);
$if %run% == 6 solve obst using mcp;
$if %run% == 6 $exit

v.l(I,J) = ub(I,J);
$if %run% == 7 solve obst using mcp;
$if %run% == 7 $exit

v.l(I,J) = (ub(I,J) + lb(I,J)) / 2;
$if %run% == 8 solve obst using mcp;
$if %run% == 8 $exit
* the starting point of MCPLIB obst-ampl.gms (a 3 by 3 grid there), on the second problem
lb(I,J) = power(sin(9.2*(xlo + dx*(ord(I)-1)))
	      * sin(9.3*(ylo + dy*(ord(J)-1))), 3);
ub(I,J) = power(sin(9.2*(xlo + dx*(ord(I)-1)))
	      * sin(9.3*(ylo + dy*(ord(J)-1))), 2)
	+ 0.02;
ub(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
ub(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;
lb(I,J)$(ord(J) eq card(J) OR ord(J) eq 1) = 0;
lb(I,J)$(ord(I) eq card(I) OR ord(I) eq 1) = 0;

v.lo(I,J) = lb(I,J);
v.up(I,J) = ub(I,J);

v.l(I,J) = max(0,lb(I,J));
$if %run% == 9 solve obst using mcp;

/* end problems from Dembo & Tulowitzki */

/* problem with a ball constraining from above */
/* %%%%%%%%%%%%%%%%%%%%%%%%
scalar
midI, midJ,
cheight		/ .55 /,
ball_rad	/ 0.5 /;


midI = (card(I) + 1) / 2;
midJ = (card(J) + 1) / 2;
* use lb as temp 
lb(I,J) = ( power(ord(I)-midI,2) + power(ord(J)-midJ,2) ) /
		(midI*midI + midJ*midJ) ;
ub(I,J) = min (2000, cheight - ball_rad*sqrt(1-lb(I,J)) );
lb(I,J) = 0;


file membrane / obst.dat /;

v.lo(I,J) = lb(I,J);
v.up(I,J) = ub(I,J);
v.l(I,J) = (ub(I,J) + lb(I,J)) / 2;
* v.l(I,J) = lb(I,J);
* v.l(I,J) = ub(I,J);

solve obst using mcp;

put membrane;

put card(I) / card(J) /;
loop (I,
    loop (J,
	put v.l(I,J):12:6 /;
	);
    put /;
);
%%%%%%%%%%%%%%%%%%%%%%% */
