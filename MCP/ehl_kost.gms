*! title: Elasto-hydrodynamic lubrication
*! source: MCPLIB, ehl_kost
*! reference: Dirkse and Ferris, Optimization Methods and Software 5 (1995) 319-345
*! tags: scalable
* Testing repository version of ehl_kost.gms from MCPLIB (Dirkse and Ferris 1995; Michael Ferris's master copy, December 2026).
* Source: the reference in the comments below.
* The three solves are instances, and the starting point of MCPLIB ehl_ampl.gms is run 4.
* MCPLIB ehl_k40, ehl_k60 and ehl_k80 differ only in the grid size, now --dimension.
* Solver limits commented out.
* Instances, selected with --run (default 1):
*   run=1  100 lbs, 500 rpm
*   run=2  175 lbs, 2500 rpm
*   run=3  250 lbs, 5000 rpm
*   run=4  100 lbs, 500 rpm, from ehl_ampl's starting point
* Option --dimension (default 100): number of grid points (MCPLIB has 40, 60, 80, 100)
$if not set run $set run 1
$if not set dimension $set dimension 100
*==>ehl_kost.gms

$TITLE Elasto-hydrodynamic lubrication
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   Reference: Michael M. Kostreva,
   "Elasto-hydrodynamic lubrication: a non-linear
   complementarity problem", Int. Journal for Num. Methods
   in Fluids (4), 377-397 (1984).

   The lubricant film gap and pressure between two lubricated
   elastic cylinders in line contact is calculated.  When the pressure
   is positive, Reynolds' equation applies and must be satisfied;
   when the pressure is 0, the surfaces must diverge.

   The load (in pounds) is represented by alpha.
   The speed (in rpm) of the cylinders is represented by lambda. 
   (alpha, lambda) pairs are given in the tables alph and lam, respectively.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% */


sets
load	/ 100lbs, 175lbs, 250lbs /,
speed	/ 500rpm, 2500rpm, 5000rpm /,
J	/ 1 * %dimension% /;
alias (I,J);

scalars
pi,
N,
delx,
w0,
xa	/ -3 /,
xf	/ 2 /,
pscale	/ 0.75 /,
alpha,
lambda;

N = card(J);
delx = (xf - xa) / N;
pi = 4 * arctan(1);

parameters
klevel,
plevel(J),
gap(I),
alph(load) /
100lbs	2.832
175lbs	3.746
250lbs	4.477 /,
w(I);

w0 = 0.5;
w(I) = 1$(ord(I) lt N) + 0.5$(ord(I) eq N);

table lam(load, speed)
	500rpm	2500rpm	5000rpm
100lbs	6.057	30.29	60.57
175lbs	1.978	9.889	19.78
250lbs	.9692	4.846	9.692	;

variable
k;		/* represents contant term in pressure equation */

positive variables
p(J);		/* pressure at point x(J) */
		/* p(0) is assumed to be 0 */

equations
psum,		/* pressures are scaled so that the
		   integral of the pressure over X = pi/2 */
reynolds(I);


psum ..	1 =e= 2/pi * sum(J, w(J) * p(J)) * delx;

reynolds(I) ..
lambda/delx * (
( power(xa + (ord(I)+.5)*delx, 2) + k + 1
  + 2/pi * (sum (J, w(J) * ((ord(J)-0.5-ord(I))*delx) *
	log(abs(ord(J)-.5-ord(I))*delx) * (p(J+1)-p(J-1)) / 2)
	+ w0 * (-0.5-ord(I)) * delx * log((ord(I)+.5)*delx) * p("1") / 2) )
- ( power(xa + (ord(I)-.5)*delx, 2) + k + 1
  + 2/pi * (sum (J, w(J) * ((ord(J)+0.5-ord(I))*delx) *
	log(abs(ord(J)+.5-ord(I))*delx) * (p(J+1)-p(J-1)) / 2)
	+ w0 * (+0.5-ord(I)) * delx * log((ord(I)-.5)*delx) * p("1") / 2) )
)

	=g=

(1/power(delx,2)) * (
(p(I+1)-p(I)) / exp(alpha*(p(I+1)+p(I))*.5) * power(
( power(xa + (ord(I)+.5)*delx, 2) + k + 1
  + 2/pi * (sum (J, w(J) * ((ord(J)-0.5-ord(I))*delx) *
	log(abs(ord(J)-.5-ord(I))*delx) * (p(J+1)-p(J-1)) / 2)
	+ w0 * (-0.5-ord(I)) * delx * log((ord(I)+.5)*delx) * p("1") / 2)
), 3)
- 
(p(I)-p(I-1)) / exp(alpha*(p(I)+p(I-1))*.5) * power(
( power(xa + (ord(I)-.5)*delx, 2) + k + 1
  + 2/pi * (sum (J, w(J) * ((ord(J)+0.5-ord(I))*delx) *
	log(abs(ord(J)+.5-ord(I))*delx) * (p(J+1)-p(J-1)) / 2)
	+ w0 * (+0.5-ord(I)) * delx * log((ord(I)-.5)*delx) * p("1") / 2)
), 3)
);

model ehl	/ psum.k, reynolds.p /;

option limrow = 0;
option limcol = 0;
* [testing repository: commented out, a solver limit]
* option iterlim = 10000;
* option iterlim = 0;
* [testing repository: commented out, a solver limit]
* option reslim = 2400;

file pressf / pressure.dat /;
file gapf / gap.dat /;
file out / pressure.out /;
/*
plevel(J) = max(0, 	pscale * (1 - abs(xa+delx*ord(J)) ));
plevel(J) = (pscale * delx * ord(J))$(ord(J) le 0.5*N)
	   + max(0,(pscale*delx*N/2 - 2*delx*(ord(J)-N/2)))$(ord(J) gt N/2);
*/

$ifThen %run% == 1
/* set problem parameters */
alpha = alph("100lbs");
lambda = lam("100lbs","500rpm");
klevel = 1.6;
/* calculate "modified Hertzian solution" using gap as x values */
gap(J) = xa + delx*ord(J);	/* use gap as temporary var */
plevel(J) = (-0.02*xa + gap(J)*.02)$(gap(J) lt -1)
	+ (sqrt(1-gap(J)*gap(J)))$(abs(gap(J)) lt 1);

* $include "pressure.in"

k.l = klevel;
p.l(J) = plevel(J);
solve ehl using mcp;



$elseIf %run% == 2
/* set problem parameters */
alpha = alph("175lbs");
lambda = lam("175lbs","2500rpm");
klevel = 1.6;
/* calculate "modified Hertzian solution" using gap as x values */
gap(J) = xa + delx*ord(J);	/* use gap as temporary var */
plevel(J) = (-0.02*xa + gap(J)*.02)$(gap(J) lt -1)
	+ (sqrt(1-gap(J)*gap(J)))$(abs(gap(J)) lt 1);

* $include "pressure.in"

k.l = klevel;
p.l(J) = plevel(J);
solve ehl using mcp;



$elseIf %run% == 3
/* set problem parameters */
alpha = alph("250lbs");
lambda = lam("250lbs","5000rpm");
klevel = 1.6;
/* calculate "modified Hertzian solution" using gap as x values */
gap(J) = xa + delx*ord(J);	/* use gap as temporary var */
plevel(J) = (-0.02*xa + gap(J)*.02)$(gap(J) lt -1)
	+ (sqrt(1-gap(J)*gap(J)))$(abs(gap(J)) lt 1);

* $include "pressure.in"

k.l = klevel;
p.l(J) = plevel(J);
solve ehl using mcp;




$elseIf %run% == 4
* the starting point of the AMPL version of this model (MCPLIB ehl_ampl.gms)
alpha = alph("100lbs");
lambda = lam("100lbs","500rpm");
klevel = 1.6;
gap(J) = xa + delx*ord(J);	/* use gap as temporary var */
plevel(J) = max(0, 1 - abs(xa+1+delx*ord(J))/2);

* $include "pressure.in"

k.l = klevel;
p.l(J) = plevel(J);
solve ehl using mcp;

$else
$abort --run must be between 1 and 4
$endIf
gap(I) = ( power(xa + (ord(I)-.5)*delx, 2) + k.l + 1
  + 2/pi * (sum (J, w(J) * ((ord(J)+0.5-ord(I))*delx) *
	log(abs(ord(J)+.5-ord(I))*delx) * (p.l(J+1)-p.l(J-1)) / 2)
	+ w0 * (+0.5-ord(I)) * delx * log((ord(I)-.5)*delx) * p.l("1") / 2) );

put pressf;
put xa:10:6, 0 /;
loop (J,
	put (xa + delx*ord(J)):10:6, p.l(J):10:6 /;
);

put gapf;
loop (I,
	put (xa + delx*(ord(I)-0.5)):10:6, gap(I):10:6 /;
);

put out;
put k.l:12:6 /;
loop (J,
	put p.l(J):10:6 /;
);
