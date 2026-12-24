*! title: Hock and Schittkowski problem 95
*! source: Hock and Schittkowski suite in PrincetonLib (GAMS World), hs095
*! reference: Hock and Schittkowski, Test Examples for Nonlinear Programming Codes, Lecture Notes in Economics and Mathematical Systems 187, Springer (1981)
*! math-type: MCP
* Testing repository version of hs095.gms from the Hock and Schittkowski Suite in PrincetonLib
*   (GAMS World, https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence), a GAMS
*   translation of Vanderbei's AMPL models (https://vanderbei.princeton.edu/ampl/nlmodels/hs/).
* Problem 95 of Hock and Schittkowski: an NLP minimizing obj, with its KKT conditions formed by
*   EMP.
* Reference: Hock, W, and Schittkowski, K, Test Examples for Nonlinear Programming Codes. Lecture
*   Notes in Economics and Mathematical Systems 187, Springer, 1981.
* The NLP solve is commented out. In its place, EMP annotations in ReSHOP syntax put the single
*   minimizing agent in Nash(), so ReSHOP forms its KKT conditions and solves them as an MCP;
*   option emp = reshop is needed for that syntax.
$Set N 6
Set I /i1*i%N%/;
Parameter u(i) /i1   0.31,i2  0.046 ,i3  0.068,i4 0.042,i5 0.028,i6  0.0134/;

Positive Variable x(i)  ;
         Variable   obj ;
Equation constr1 , constr2 , constr3 , constr4 , def_obj ;

Def_obj.. obj=e=4.3*x['i1'] + 31.8*x['i2'] + 63.3*x['i3'] + 15.8*x['i4'] + 68.5*x['i5'] +4.7*x['i6'];

constr1..   17.1*x['i1'] +  38.2*x['i2'] +  204.2*x['i3'] +
           212.3*x['i4'] + 623.4*x['i5'] + 1495.5*x['i6'] -
             169*x['i1']*x['i3'] -  3580*x['i3']*x['i5'] -
            3810*x['i4']*x['i5'] - 18500*x['i4']*x['i6'] -
           24300*x['i5']*x['i6'] =g= 4.97 ;

constr2..   17.9*x['i1'] +  36.8*x['i2'] +  113.9*x['i3'] +
           169.7*x['i4'] + 337.8*x['i5'] + 1385.2*x['i6'] -
            139*x['i1']*x['i3'] -  2450*x['i4']*x['i5'] -
          16600*x['i4']*x['i6'] - 17200*x['i5']*x['i6'] =g= -1.88 ;

constr3.. -273*x['i2'] - 70*x['i4'] - 819*x['i5'] + 26000*x['i4']*x['i5']
          =g= -29.08;

constr4..   159.9*x['i1'] -  311*x['i2']  +   587*x['i4'] +
              391*x['i5'] + 2198*x['i6'] - 14000*x['i1']*x['i6'] =g= -78.02;
x.up[i] = u(i);

x.l['i1'] = 0;
x.l['i2'] = 0;
x.l['i3'] = 0;
x.l['i4'] = 0;
x.l['i5'] = 0;
x.l['i6'] = 0;

*"optimal solution as starting point ";
*x.l['i1'] = 0;
*x.l['i2'] = 0;
*x.l['i3'] = 0;
*x.l['i4'] = 0;
*x.l['i5'] = 0;
*x.l['i6'] = 0.0033233033;

Model hs095 /all/ ;

* [testing repository: commented out, the NLP solve; the model is solved using EMP below]
* Solve hs095 using nlp minimazing obj ;
embeddedCode reshop:
opt: min obj x constr1 constr2 constr3 constr4 def_obj
equ: Nash(opt)
endEmbeddedCode
* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;
solve hs095 using emp;

obj.l = obj.l - 0.015619514;

display obj.l;
