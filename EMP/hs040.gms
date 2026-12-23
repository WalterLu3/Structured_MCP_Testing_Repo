*! title: Hock and Schittkowski problem 40
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs040
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations
* Testing repository version of hs040.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 40 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*4/;

Variable  x[I],
           Obj;

Equation Eq_1,
         Eq_2,
         Eq_3,
         Def_obj;

Eq_1..     power(x['1'],3) + sqr(x['2']) =e= 1;
Eq_2..    sqr(x['1'])*x['4'] - x['3']    =e= 0;
Eq_3..    sqr(x['4']) - x['2']           =e= 0;
Def_obj.. Obj=e= -x['1']*x['2']*x['3']*x['4'];

x.l['1'] =  0.8;
x.l['2'] =  0.8;
x.l['3'] =  0.8;
x.l['4'] =  0.8;

* "optimal solution as starting point ";
*x.l['1'] =  0.793701;
*x.l['2'] =  0.707107;
*x.l['3'] =  0.529732;
*x.l['4'] =  0.840896;

Model hs040 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs040 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Eq_3 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs040 using emp;
display x.l  ;
display obj.l;

* optimal     obj = -0.25
