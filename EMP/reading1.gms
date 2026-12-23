*! title: Optimal control with state constraints (Lyle and Nichols)
*! source: CUTE problem READING1, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: MCP
*! tags: fixed-vars, scalable
* Testing repository version of reading1.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem READING1: Optimal control with state constraints (Lyle and Nichols). CUTE
*   classification OOR2-MN-V-V.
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

*   Source:
*   S. Lyle and N.K. Nichols,
*   "Numerical Methods for Optimal Control Problems with State Constraints",
*   Numerical Analysis Report 8/91, Dept of Mathematics,
*   University of Reading, UK.

*   SIF input: Nick Gould, July 1991.

*   classification OOR2-MN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 5000
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$set N %dimension%
Set I / i0*i%N% / ;

Set Right(i) / i1*i%N% / ;

Parameter   a ;  a =    0.07716  ;
Parameter  pi ; pi = 4*arctan(1) ;

Variable  x[i] , u[i] , f ;

Equation cons1(i) , Def_obj ;

Def_obj..
f =e=sum{i$Right(I),(-u[i]  *sqr(x[i]  -cos(2*pi* (ord(i)-1)   /%n%))/(2*%n%) -
                      u[i-1]*sqr(x[i-1]-cos(2*pi*((ord(i)-1)-1)/%n%))/(2*%n%))};

cons1(i)$Right(I)..
           x[i]*u[i]/(2*a) + x[i-1]*u[i-1]/(2*a) +
           x[i]*%n% - x[i-1]*%n% +
           u[i]  *cos(2*pi* (ord(i)-1)   /%n%)/(-2*a) +
           u[i-1]*cos(2*pi*((ord(i)-1)-1)/%n%)/(-2*a) =e= 0;

x.lo[i] =-0.5 ; x.up[i] = 0.5 ;
u.lo[i] = 0.0 ; u.up[i] = 1.0 ;

x.l[i]  = 0.0 ;
u.l[i]  = 0.0 ;

x.fx['i0'] = 0.25;

Model reading1 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve reading1  using nlp minimazing f ;
embeddedCode reshop:
opt: min f x u cons1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve reading1 using emp;

display f.l; display x.l;
