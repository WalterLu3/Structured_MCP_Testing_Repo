*! title: Hock and Schittkowski problem 4
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs004
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: NCP
* Testing repository version of hs004.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 4 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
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

Def_obj.. Obj =e=  power((x['1']+1),3)/3 + x['2'];

x.lo['1'] = 1    ;
x.lo['2'] = 0    ;

x.l['1']  = 1.125;
x.l['2']  = 0.125;

Model hs004 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs004 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs004 using emp;

display x.l  ;
display obj.l;
