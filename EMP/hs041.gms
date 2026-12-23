*! title: Hock and Schittkowski problem 41
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs041
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs041.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 41 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*4/;

Positive Variable  x[I];
         Variable   Obj;

Equation Eq_1,
         Def_obj;
Eq_1..    x['1']+2*x['2']+2*x['3']-x['4'] =e= 0;
Def_obj.. Obj   =e=2-x['1']*x['2']*x['3']      ;

* string below important for GAMS version of model
x.lo['1'] = 0.000001;

x.up['1'] = 1;
x.up['2'] = 1;
x.up['3'] = 1;
x.up['4'] = 2;

x.l['1'] =  2;
x.l['2'] =  2;
x.l['3'] =  2;
x.l['4'] =  2;

* "optimal solution as starting point ";
*x.l['1'] =  2/3;
*x.l['2'] =  1/3;
*x.l['3'] =  1/3;
*x.l['4'] =  2  ;

Model hs041 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs041 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs041 using emp;
display x.l  ;
display obj.l;

* optimal     obj =   52/27

parameter a; a=52/27;
 display  a;
