*! title: Nonlinear optimal control (Hager)
*! source: CUTE problem HAGER2, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: fixed-vars, linear-equations, scalable
* Testing repository version of hager2.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem HAGER2: Nonlinear optimal control (Hager). CUTE classification OLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 5000, CUTE's size; at least 2): N, the number of time steps.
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

*   Source: problem P2 in
*   W.W. Hager,
*   "Multiplier Methods for Nonlinear Optimal Control",
*   SIAM J. on Numercal Analysis 27(4): 1061-1080, 1990.

*   SIF input: Ph. Toint, March 1991.

*   classification OLR2-AN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 5000
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set N %dimension%
Set I  / i0*i%N% / ;
Set Right(i) / i1*i%N% / ;

Parameter  h ; h = 1/%n% ;

Variable x(i) , u(i) , f ;

Equation cons1(i) , Def_obj ;


cons1(i).. (%n%-0.25)*x[i] - (%n%+0.25)*x[i-1] - u[i] =e= 0;

Def_obj.. f =e= sum{i$Right(i), h*(sqr(x[i-1]) +
                                   x[i-1]*x[i] +
                                   sqr(x[i]))/6 } +
                sum{i$Right(i), h*sqr(u[i])/4 } ;

x.l[i] = 0.0 ;
u.l[i] = 0.0 ;
x.fx['i0'] = 1.0 ;

Model hager2 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hager2 using nlp minimazing f ;
embeddedCode reshop:
opt: min f x u cons1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hager2 using emp;

Display x.l ;
Display f.l ;
