*! title: Hock and Schittkowski problem 5
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs005
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
*! tags: multiple-solutions
* Testing repository version of hs005.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 5 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)
Set I /1*2/;

Variable x[I],
          Obj;

Equation Def_obj;

Def_obj..
Obj=e=sin(x['1']+x['2'])+sqr(x['1']-x['2'])-1.5*x['1']+2.5*x['2']+1;

x.lo['1'] =-1.5;
x.lo['2'] =-3  ;
x.up['1'] = 4  ;
x.up['2'] = 3  ;

x.l['1'] = 0;
x.l['2'] = 0;

Model hs005 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs005 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs005 using emp;

display x.l  ;
display obj.l;
parameter a; a =-(sqrt(3)/2 + 3.14159/3);
display a;
