*! title: Hock and Schittkowski problem 28
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs028
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: AVI
*! tags: linear-equations
* Testing repository version of hs028.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 28 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*3/;

Variable  x[I], Obj;

Equation Eq_1,Def_obj;

Eq_1..      x['1'] + 2*x['2'] + 3*x['3'] =e= 1;
Def_obj..   Obj =e= sqr(x['1'] + x['2']) + sqr(x['2'] + x['3']);

x.l['1'] =  -4;
x.l['2'] =   1;
x.l['3'] =   1;

* "optimal solution as starting point ";
*x.l['1'] =   0.5;
*x.l['2'] =  -0.5;
*x.l['3'] =   0.5;

Model hs028 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs028 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs028 using emp;
display x.l  ;
display obj.l;

* optimal obj =  + 0.0 ;
