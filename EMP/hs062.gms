*! title: Hock and Schittkowski problem 62
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs062
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs062.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 62 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 3
Set I /i1*i%N%/;

Positive Variable X(i) ;
Variable Obj ;
Equation constr1, Def_obj ;

Def_obj..  obj =e= -32.174*
              (255*log((x['i1']+x['i2']+x['i3']+0.03)          /
                   (0.09*x['i1'] + x['i2'] + x['i3'] + 0.03))
       +280*log((x['i2']+x['i3']+0.03)/(0.07*x['i2'] + x['i3'] + 0.03))
       +290*log((x['i3']+0.03)/(0.13*x['i3'] + 0.03))) ;

constr1.. x['i1'] + x['i2'] + x['i3'] =e= 1;

x.up[i]   = 1.0;
x.l['i1'] = 0.7;
x.l['i2'] = 0.2;
x.l['i3'] = 0.1;

*let x[1] := 0.6178126908;
*let x[2] := 0.328202223;
*let x[3] := 0.5398508606e-1;

Model hs062 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs062 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj X constr1 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs062 using emp;

obj.l = obj.l + 26272.51448;
display x.l;
display obj.l;
