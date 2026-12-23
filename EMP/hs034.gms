*! title: Hock and Schittkowski problem 34
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs034
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs034.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 34 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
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

Eq_1..     x['2'] =g=  exp(x['1']);
Eq_2..     x['3'] =g=  exp(x['2']);
Def_obj..  Obj    =e= -x['1']     ;


x.up['1'] =  100 ;
x.up['2'] =  100 ;
x.up['3'] =   10 ;

x.l['1'] =  0   ;
x.l['2'] =  1.05;
x.l['3'] =  2.9 ;

*"optimal solution as starting point ";
*x.l['1'] =  0.83403;
*x.l['2'] =  2.30258;
*x.l['3'] =  10     ;

Model hs034 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs034 using nlp minimaze Obj;
embeddedCode reshop:
opt: min Obj x Eq_1 Eq_2 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs034 using emp;
display x.l  ;
display obj.l;

* optimal obj = -log(log(10)) ;
  parameter a;a=-log(log(10));
  display a;
