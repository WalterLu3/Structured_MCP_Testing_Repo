*! title: Hock and Schittkowski problem 37
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs037
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: NCP
*! tags: multiple-solutions
* Testing repository version of hs037.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 37 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1*3/;

Positive Variable  x[I];
Variable            Obj;

Equation Eq_1,Eq_2,Def_obj;

Eq_1..       x['1'] + 2*x['2'] + 2*x['3'] =l= 72;
Eq_2..       x['1'] + 2*x['2'] + 2*x['3'] =g=  0;
Def_obj..    Obj=e=-x['1']*x['2']*x['3']        ;


x.l['1'] =  10;
x.l['2'] =  10;
x.l['3'] =  10;

* "optimal solution as starting point ";
*x.l['1'] =  24;
*x.l['2'] =  12;
*x.l['3'] =  12;

Model hs037 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs037 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs037 using emp;
display x.l  ;
display obj.l;

* optimal     obj =-3456
