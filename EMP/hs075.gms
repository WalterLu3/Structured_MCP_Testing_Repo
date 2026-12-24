*! title: Hock and Schittkowski problem 75
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs075
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs075.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 75 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 4
Set I /i1*i%N%/;

Parameter a ;  a = 0.48;
Parameter  l(i); l['i1'] =  0 ; l['i2'] =  0 ;
                 l['i3'] = -a ; l['i4'] = -a ;
Parameter  u(i); u['i1'] =1200 ; u['i2'] =1200 ;
                 u['i3'] =  a  ; u['i4'] =  a  ;

Variable x(i) , obj ;
Equation constr1a , constr1b , constr2 , constr3 , constr4 ,  Def_obj ;

constr1a..     -a =l= x['i4'] - x['i3'] ;
constr1b..      a =g= x['i4'] - x['i3'] ;
constr2.. x['i1'] =e= 1000*sin(-x['i3']-0.25)+1000*sin(       -x['i4']-0.25)+ 894.8 ;
constr3.. x['i2'] =e= 1000*sin( x['i3']-0.25)+1000*sin(x['i3']-x['i4']-0.25)+ 894.8 ;
constr4..       0 =e= 1000*sin( x['i4']-0.25)+1000*sin(x['i4']-x['i3']-0.25)+1294.8 ;

Def_obj..  obj =e= 3*x['i1'] + 0.000001 * power(x['i1'],3)  +
                   2*x['i2'] + 0.000002 * power(x['i2'],3)/3  ;


x.l['i1'] = 0 ;
x.l['i2'] = 0 ;
x.l['i3'] = 0 ;
x.l['i4'] = 0 ;


* "optimal solution as starting point \n";
*x.l['i1'] =  776.1592     ;
*x.l['i2'] =  925.1949     ;
*x.l['i3'] =    0.05110879 ;
*x.l['i4'] =   -0.4288911  ;

Model hs075 /all/;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs075 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1a constr1b constr2 constr3 constr4 Def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs075 using emp;

obj.l = obj.l - 5174.4129;
display x.l;
display obj.l;
