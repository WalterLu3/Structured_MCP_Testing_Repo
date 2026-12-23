*! title: Convex regression and data smoothing (Li and Swetits)
*! source: CUTE problem LISWET1, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
* Testing repository version of liswet1.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem LISWET1: Convex regression and data smoothing (Li and Swetits). CUTE classification
*   QLR2-AN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 10000, CUTE's size; at least 2): N, the number of data points (N+2
*   variables).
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

*   Source:
*   W. Li and J. Swetits,
*   "A Newton method for convex regression, data smoothing and
*   quadratic programming with bounded constraints",
*   SIAM J. Optimization 3 (3) pp 466-488, 1993.

*   SIF input: Nick Gould, August 1994.

*   classification QLR2-AN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 10000
$ifE %dimension%<2 $abort 'dimension must be at least 2'
$eval N %dimension%+2
$set N1 %dimension%
$eval N2 %dimension%+1


Set i /i1*i%N%/;
Set left(i) /i1*i%N1%/;
$Set M 2
Set j /j0*j%M%/;
parameter B(j) ; B('j0') = 1         ;
                 B('j1') = B('j0')   ;
                 B('j2') = B('j1')*2 ;

parameter C(j) ; C('j0')= 1                          ;
                 C('j1')=-B['j%M%']/(B['j1']*B['j1']);
                 C('j2')= B['j%M%']/(B['j2']*B['j0']);

parameter T(i) ; T(i) = (ord(i)-1)/(%N2%);

Variable x(i) , f ;
Equation cons1(i) , Def_obj ;

cons1(i)$left(i).. C['j0']*x[i+2]+C['j1']*x[i+1]+C['j2']*x[i] =g= 0;

Def_obj..          f =e= sum{i,(-(sqrt(T[i])+0.1*sin(ord(i)))*x[i] )} +
                         sum{i,(0.5*sqr(sqrt(T[i])+0.1*sin(ord(i))))} +
                         sum{i,(0.5*sqr(x[i])                 )}  ;

x.l(i) = 0 ;

Model liswet1 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve liswet1 using nlp minimize f ;
embeddedCode reshop:
opt: min f x cons1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve liswet1 using emp;

display b ;

display c ;
display t ;

display x.l ;
display f.l ;
