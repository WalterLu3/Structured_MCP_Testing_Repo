*! title: Hock and Schittkowski problem 42
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs042
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: fixed-vars
* Testing repository version of hs042.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 42 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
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

Eq_1..     sqr(x['3'])+sqr(x['4'])=e=2;
Def_obj..  Obj=e=sqr(x['1']-1)+sqr(x['2']-2)+sqr(x['3']-3)+sqr(x['4']-4);


x.fx['1'] =  2;
x.l['2']  =  1;
x.l['3']  =  1;
x.l['4']  =  1;

* "optimal solution as starting point ";
*x.l['1'] =  2;
*x.l['2'] =  2;
*x.l['3'] =  0.848529;
*x.l['4'] =  1.13137;

Model hs042 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs042 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs042 using emp;
display x.l  ;
display obj.l;

* optimal     obj =   28 - 10*sqrt(2)

parameter a; a=28 - 10*sqrt(2);
 display  a;
