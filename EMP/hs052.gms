*! title: Hock and Schittkowski problem 52
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs052
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: AVI
*! tags: linear-equations
* Testing repository version of hs052.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 52 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 5
Set I /i1*i%N%/;

Variable x(i) , obj ;

Equation Constr1, Constr2, Constr3, Def_obj ;

Def_obj..
obj =e= sqr(4*x['i1']-x['i2']) + sqr(x['i2']+x['i3']-2) + sqr(x['i4']-1) + sqr(x['i5']-1)  ;

constr1.. x['i1'] + 3*x['i2'] =e= 0;
constr2.. x['i3'] +   x['i4'] - 2*x['i5'] =e= 0;
constr3.. x['i2'] -   x['i5'] =e= 0;

x.l['i1'] = 2;
x.l['i2'] = 2;
x.l['i3'] = 2;
x.l['i4'] = 2;
x.l['i5'] = 2;

Model hs52 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs52 using nlp minimazing obj;
embeddedCode reshop:
opt: min obj x Constr1 Constr2 Constr3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs52 using emp;

obj.l= obj.l - 1859/349;

display x.l;

display obj.l ;
