*! title: Hock and Schittkowski problem 3
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs003
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: AVI
*! tags: multiple-solutions
* Testing repository version of hs003.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 3 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
* Shitkovski AMPL model  (translation to GAMS)

Set I /1,2/;

Variable  x[I],Obj;

Equation Def_obj;

Def_obj.. Obj=e=x['2'] + 0.00001* sqr(x['2']-x['1']);

x.lo['2']=0;

x.l['1'] = 10;
x.l['2'] =  1;

Model hs003 /all/;
* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs003 using nlp minimaze obj;
embeddedCode reshop:
opt: min obj x Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs003 using emp;

display x.l  ;
display obj.l;
