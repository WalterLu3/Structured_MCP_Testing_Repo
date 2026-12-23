*! title: Discretized optimal control (Betts)
*! source: CUTE problem UBH1, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: fixed-vars, scalable
* Testing repository version of ubh1.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem UBH1: Discretized optimal control (Betts). CUTE classification QLR2-MN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 2000, CUTE's size; at least 2): N, the number of time steps.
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

*   Source: unscaled problem 1
*   (ODE = 1, CLS = 1, GRD = 1, MET = T, SEED = 0.) in
*   J.T. Betts and W.P. Huffman,
*   "Sparse Nonlinear Programming Test Problems (Release 1.0)",
*   Boeing Computer services, Seattle, July 1993.

*   SIF input: Ph.L. Toint, October 1993.

*   classification QLR2-MN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 2000
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set N %dimension%
Set t  / t0*t%N% / ;
Set Left_t(t)  / t1*t%N% / ;

$Set M   6
$Set M3  3
Set i  / i1*i%M% / ;
Set Left(i)  / i1*i%M3% / ;

Parameter t0 ; t0 =    0.0 ;
Parameter tf ; tf = 1000.0 ;

Parameter k ; k = (tf-t0)/%N%;

Variable y(i,t) , u(i,t) , f ;

Equation cons1(i,t) , cons2(i,t) , Def_obj ;

cons1(i,t)$(Left(i)and Left_t(t)).. y[i,t]-y[i,t-1]     - k*y[i+3,t-1]/2 - k*y[i+3,t]/2 =e= 0 ;

cons2(i,t)$(Left(i)and Left_t(t)).. y[i+3,t]-y[i+3,t-1] - k*u[i,t-1]/2   - k*u[i,t]/2   =e= 0 ;

Def_obj.. f =e= sum{i$Left(i),(sum{t$Left_t(t),(k*(sqr(u[i,t]) + sqr(u[i,t-1]))/2)})} ;

y.fx['i1','t0'] = 1000.0 ;
y.fx['i2','t0'] = 1000.0 ;
y.fx['i3','t0'] = 1000.0 ;
y.fx['i4','t0'] =  -10.0 ;
y.fx['i5','t0'] =   10.0 ;
y.fx['i6','t0'] =  -10.0 ;

y.fx[i,'t%N%'] =    0.0 ;
y.l[i,t]       =    0.0 ;
u.lo[i,t]      =   -1.0 ;
u.up[i,t]      =    1.0 ;
u.l[i,t]       =    0.0 ;

Model ubh1 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve ubh1 using nlp minimazing f ;
embeddedCode reshop:
opt: min f y u cons1 cons2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve ubh1 using emp;

Display f.l ;
