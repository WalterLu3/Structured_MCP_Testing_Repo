*! title: Cahn-Hilliard gradient theory (Blowey and Elliott), nonconvex
*! source: CUTE problem BLOWEYA, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: multiple-solutions, nonconvex, scalable
* Testing repository version of bloweya.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem BLOWEYA: Cahn-Hilliard gradient theory (Blowey and Elliott), nonconvex. CUTE
*   classification QLR2-MN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 1000, CUTE's size; at least 5): N, the number of intervals (a
*   multiple of 5).
* Cute AMPL model  (translation to GAMS)
*
* AMPL Model by Hande Y. Benson
*
* Copyright (C) 2001 Princeton University
* All Rights Reserved
*
* Permission to use, copy, modify, and distribute this software and
* its documentation for any purpose and without fee is hereby
* granted, provided that the above copyright notice appear in all
* copies and that the copyright notice and this
* permission notice appear in all supporting documentation.

*   Source: a simplification of
*   J.F. Blowey and C.M. Elliott,
*   "The Cahn-Hilliard gradient theory for phase separation with
*   non-smooth free energy Part II: Numerical analysis",
*   European Journal of Applied Mathematics (3) pp 147-179, 1992.

*   SIF input: Nick Gould, August 1996

*   classification QLR2-MN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 1000
$ifE %dimension%<5 $abort 'dimension must be at least 5'
$set N %dimension%
$eval M %dimension%-1
$eval B1 floor(%dimension%/5)+1
$eval B2 floor(2*%dimension%/5)+1
$eval B3 floor(3*%dimension%/5)+1
$eval B4 floor(4*%dimension%/5)+1

Set i /i0*i%N%/;
Set inside(i) /i1*i%M%/;


parameter  A; A= 1/5;
parameter  B; B= 2/5;
parameter  C; C= 3/5;
parameter  D; D= 4/5;

parameter INT;  INT = %N%*(1+A+B-C-D);

parameter v[i];

v[i]$(ord(i) le %B1%)                     = 1.0                               ;
v[i]$((ord(i) ge %B1%+1)and(ord(i) le %B2%))=( 1-(ord(i)-1-%N%*A)*2/(%N%*(B-A)));
v[i]$((ord(i) ge %B2%+1)and(ord(i) le %B3%))=-1.0                               ;
v[i]$((ord(i) ge %B3%+1)and(ord(i) le %B4%))=(-1+(ord(i)-1-%N%*C)*2/(%N%*(D-C)));
v[i]$((ord(i) ge %B4%+1)and(ord(i) le %N%))= 1.0                               ;

Variable u[i], W[i], f    ;

Equation Eq_1, Eq_2, Eq_3(i), Eq_4, Def_obj ;

Eq_1..              0.5*u['i0']+sum{i$inside(i),u[i]}+0.5*u['i%N%']=e=0.2*INT;
Eq_2..              u['i0'] - u['i1'] - 1/sqr(%N%)*w['i0']         =e= 0     ;
Eq_3(i)$inside(i).. 2*u[i] - u[i+1] - u[i-1] - 1/sqr(%N%)*w[i]     =e= 0     ;
Eq_4..              u['i%N%'] - u['i%M%'] - 1/sqr(%N%)*w['i%N%']   =e= 0     ;

Def_obj.. f=e= -2*u['i0']*u['i1'] + sqr(u['i0'])                    +
                sum{i$inside(i),(-2*u[i]*u[i+1] +2*sqr(u[i]))}      +
                sqr(u['i%N%'])                                      +
                sum{i,1/sqr(%N%)*u[i]*w[i]}                         +
                sum{i,(-1/sqr(%N%)*v[i]*u[i]-2/sqr(%N%)*v[i]*w[i])} +
                (v['i1']-v['i0'])*u['i0']                           +
                sum {i$inside(i),(v[i-1]-2*v[i]+v[i+1])*u[i]}       +
                (v['i%M%']-v['i%N%'])*u['i%N%']                       ;

u.lo[i] =-1.0  ;
u.up[i] = 1.0  ;
w.l[i]  =-1.0  ;
u.l[i]  = v[i] ;
*w.lo[i] =   0.0  ;
w.l[i] =   0.0  ;

Model bloweya /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve bloweya using nlp minimize f;
embeddedCode reshop:
opt: min f u W Eq_1 Eq_2 Eq_3 Eq_4 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve bloweya using emp;

display u.l;
display w.l;
display f.l;
