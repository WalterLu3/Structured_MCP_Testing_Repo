*! title: Kojima/Shindo
*! source: MPECLib (GAMS World), kojshin3
*! reference: Kojima and Shindo's four-variable NCP (MCPLIB's kojshin; reference in the comments below) as the equilibrium constraint, minimizing x(3) (MPECLib changelog, 8 Mar 2002). MPECLib's references.md gives Kehoe's paper on multiple equilibria for kojshin3 and kojshin4, which does not describe them
* Testing repository version of misc/kojshin3.gms from MPECLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence).
* MPECLib instance: kojshin3.
* Source: Kojima and Shindo's four-variable NCP (MCPLIB's kojshin; reference in the comments
*   below) as the equilibrium constraint, minimizing x(3) (MPECLib changelog, 8 Mar 2002).
*   MPECLib's references.md gives Kehoe's paper on multiple equilibria for kojshin3 and kojshin4,
*   which does not describe them.
* Unchanged apart from this header.
*==> kojshin.gms

$TITLE KOJIMA/SHINDO
$offsymxref offsymlist offuellist offuelxref
$inlinecom /* */

/* ****************************************************************

This simple four-variable problem was given by:
M. Kojima and S. Shindo, "Extensions of Newton and Quasi-Newton
Method to PC^1 equations", Journal of Operations Research Society of
Japan (29) p352-374.

Two solutions: x1 = (1.2247, 0, 0, 0.5), x2 = (1, 0, 3, 0).

******************************************************************* */

sets
J       / 1 * 4 / ;
alias (J,I);

variable obj;

positive variables
         x(J);

equations
         f(I), cost;

f(I) ..
        (3*sqr(x("1"))+2*x("1")*x("2")+2*sqr(x("2"))+x("3")+3*x("4")-6
         )$(ord(I) eq 1)
        + (2*sqr(x("1"))+x("1")+sqr(x("2"))+10*x("3")+2*x("4")-2)$(ord(I) eq 2)
        + (3*sqr(x("1"))+x("1")*x("2")+2*sqr(x("2"))+2*x("3")+9*x("4")-9
           )$(ord(I) eq 3)
        + (sqr(x("1"))+3*sqr(x("2"))+2*x("3")+3*x("4")-3)$(ord(I) eq 4)
        =g= 0;

cost..  obj =e= x("3");

model kojshin / cost, f.x /;

x.l(J) = 100;

solve kojshin using mpec minimizing obj;





