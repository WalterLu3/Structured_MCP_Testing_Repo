*! title: Optimal control with a degenerate solution (Murtagh and Saunders)
*! source: CUTE problem OPTCDEG2, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: MCP
*! tags: fixed-vars, multiple-solutions, scalable
* Testing repository version of optcdeg2.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem OPTCDEG2: Optimal control with a degenerate solution (Murtagh and Saunders). CUTE
*   classification QQR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 400, CUTE's size; at least 2): T, the number of time steps.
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

*   Source:
*   B. Murtagh and M. Saunders,
*   Mathematical Programming studies 16, pp 84-117,
*   (example 5.11)

*   SIF input: Nick Gould, June 1990.
*              Todd Plantenga, August 1995.

*   classification QQR2-AN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 400
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set t %dimension%
$eval t1 %dimension%-1

Set i /i0*i%t%/;
Set Left(i)   /i0*i%t1%/;
Set inside(i) /i1*i%t1%/;

Parameter        dt ;       dt = 20/%t%        ;
Parameter        a1 ;       a1 = dt/2        ;
Parameter  springkm ; springkm = 0.02        ;
Parameter   damping ;  damping = 0.05        ;
Parameter        c1 ;       c1 = springkm*dt ;
Parameter        c2 ;       c2 = damping*dt  ;

Variable x(i) , y(i) , u(i) , f ;

Equation cons1(i) , cons2(i) , Def_obj ;

cons1(i)$Left(i).. x[i+1]-x[i]-dt*y[i] =e= 0.0;
cons2(i)$Left(i).. y[i+1]-y[i]-dt*u[i]+c1*x[i]+c2*sqr(y[i]) =e= 0.0;
Def_obj.. f=e= a1*sum{i, sqr(x[i]) };

y.lo[i]       = -1.0 ;
y.up[i]       =  1.0 ;
u.lo[i]       = -0.2 ;
u.up[i]       =  0.2 ;

u.l[i]   =  0.0 ;
x.l[i]   =  0.0 ;

x.fx['i0']   = 10.0 ;
y.fx['i0']   =  0.0 ;
y.fx['i%t%'] =  0.0 ;

Model optcdeg2 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve optcdeg2 using nlp minimazing f ;
embeddedCode reshop:
opt: min f x y u cons1 cons2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve optcdeg2 using emp;

display f.l;
display x.l, y.l, u.l ;
