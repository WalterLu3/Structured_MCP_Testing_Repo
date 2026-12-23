*! title: Hock and Schittkowski problem 9
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs009
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: nonlinear-equations, multiple-solutions
* Testing repository version of hs009.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 9 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)
parameter pi; pi = 3.14159;
Set I /1,2/;

Variable  x[I],Obj;
Equation Eq_1, Def_obj;

Def_obj.. obj =e= sin(pi*x['1']/12)*cos(pi*x['2']/16);
Eq_1..      0 =e= 4*x['1']-3*x['2']                  ;

x.l['1'] = 0;
x.l['2'] = 0;

* x.l['1'] = -3;
* x.l['2'] = -4;

Model hs009 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs009 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs009 using emp;

display x.l  ;
display obj.l;
