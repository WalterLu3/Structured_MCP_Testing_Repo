*! title: Optimal knot placement for ODE collocation (Gould)
*! source: CUTE problem GOULDQP2, from PrincetonLib (GAMS World)
*! reference: Bongartz, Conn, Gould and Toint, ACM TOMS 21 (1995) 123-160
*! math-type: AVI
*! tags: scalable
* Testing repository version of gouldqp2.gms from the CUTE models in PrincetonLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS translation of H.
*   Y. Benson's AMPL version (https://vanderbei.princeton.edu/ampl/nlmodels/cute/) of a CUTE
*   problem.
* CUTE problem GOULDQP2: Optimal knot placement for ODE collocation (Gould). CUTE classification
*   QLR2-MN-V-V.
* Reference: I. Bongartz, A. R. Conn, N. I. M. Gould and Ph. L. Toint, CUTE: Constrained and
*   unconstrained testing environment, ACM Transactions on Mathematical Software 21 (1995)
*   123-160.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Option --dimension (default 350, CUTE's size; at least 3): K, the number of knots.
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

*   Source: a problem of optimal knot placement in a scheme for
*   ordinary differential equations with boundary values suggested
*   by J. R. Kightley, see N. I. M. Gould, "An algorithm for
*   large-scale quadratic programming", IMA J. Num. Anal (1991),
*   11, 299-324, problem class 2.

*   SIF input: Nick Gould, December 1991

*   classification QLR2-MN-V-V

* [testing repository: the size is the option --dimension, default CUTE's; the sizes that depend on it are computed from it]
$if not set dimension $set dimension 350
$ifE %dimension%<3 $abort 'dimension must be at least 3'
$eval K_0 %dimension%+1
$set K %dimension%
$eval K_1 %dimension%-1
$eval K_2 %dimension%-2



Set i /i1*i%K_0%/;
Set inside(i)  /i1*i%K%/;
Set inside1(i) /i1*i%K_1%/;
Set inside2(i) /i1*i%K_2%/;

parameter alpha(i);

   alpha(i)    = 1.0 + exp(log(1.01)*ord(i))  ;
   alpha('i1') = 2.0                          ;



Variable knot(i) , space(i) , f ;
Equation cons1(i) , def_obj ;

cons1(i)$inside1(i)..   space[i]-knot[i+1]+knot[i] =e= 0;

def_obj..               f=e= sum{i$inside2(i),(0.5*sqr(space[i+1]-space[i]))};

knot.lo(i)$inside(i) = alpha(i)   ;
knot.up(i)$inside(i) = alpha(i+1) ;
knot.l(i)$inside(i)  = alpha(i)   ;

space.lo(i)$inside1(i) = 0.4*(alpha(i+2)-alpha(i)) ;
space.up(i)$inside1(i) = 0.6*(alpha(i+2)-alpha(i)) ;
space.l(i)$inside1(i)  = alpha(i+1)-alpha(i)       ;

Model gouldqp2 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve gouldqp2 using nlp minimize f;
embeddedCode reshop:
opt: min f knot space cons1 def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve gouldqp2 using emp;

display alpha    ;
display  knot.l  ;
display space.l  ;
display     f.l  ;
