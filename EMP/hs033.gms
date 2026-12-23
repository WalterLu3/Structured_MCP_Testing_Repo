*! title: Hock and Schittkowski problem 33
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs033
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs033.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 33 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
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

Eq_1..    sqr(x['1'])+sqr(x['2'])             =l= sqr(x['3']);
Eq_2..    sqr(x['1'])+sqr(x['2'])+sqr(x['3']) =g= 4          ;
Def_obj.. Obj=e=(x['1']-1)*(x['1']-2)*(x['1']-3)+x['3']      ;

x.up['3']=  5;
* string below important for GAMS version of model
x.lo['2']=0.0000001;
x.l['1'] =  0;
x.l['2'] =  0;
x.l['3'] =  3;

* "optimal solution as starting point ";
*x.l['1'] =  0;
*x.l['2'] =  sqrt(2);
*x.l['3'] =  sqrt(2);

Model hs033 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs033 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs033 using emp;
display x.l  ;
display obj.l;

* optimal obj = sqrt(2) - 6 ;
  parameter a; a=sqrt(2)-6;
  display a;
