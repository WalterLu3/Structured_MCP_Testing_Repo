*! title: Linear bilevel program of Clark and Westerberg (1990), Floudas et al. 9.1.1
*! source: MPECLib (GAMS World), ex9_1_1m
* Testing repository version of cfloudas/ex9_1_1m.gms from MPECLib (GAMS World,
*   https://github.com/GAMS-dev/gamsworld, commit 3d680c4; MIT licence).
* MPECLib instance: ex9_1_1m.
* References (MPECLib):
*   Floudas, C A, Pardalos, P M, Adjiman, C S, Esposito, W R, Gumus, Z H, Harding, S T, Klepeis, J
*     L, Meyer, C A, and Schweiger, C A, Handbook of Test Problems in Local and Global
*     Optimization. Kluwer Academic Publishers, 1999.
*   Clark, P A, and Westerberg, A W, Bilevel Programming for Steady-State Chemical Process
*     Design-i. Fundamentals and Algorithms. Comput. Chem. Eng. 14 (1990), 87.
* Unchanged apart from this header.
* Test problem 9.2.1 in the Test Collection Book
* Test problem 9.1.1 in the web page
* Test problem from Clark and Westerberg 1990
* modified by Steven Dirkse:
*   - back to "original form" (EC not done as slacks)
*   - put into matrix notation

SET i /i1*i5/; 
SET j /j1*j2/;

table A(i,j)
	j1	j2
i1	 1	 4
i2	 3	-2
i3	 1	-3
i4	-1
i5	1		;

parameter c(j) /
j1	 -1
/;

parameter b(i) /
i1	 16
i2	 48
i3	 -12
i4	 0
i5	 4
/;

parameter E(i) /
i1	 -2
i2	 8
i3	 -2
/;


VARIABLES

y(j), z;

POSITIVE VARIABLES

x, u(i);

EQUATIONS

ob, con(i), kt(j);

* Outer Objective function

ob.. - x - 3*y('j1') + 2*y('j2') =e= z;

* KKT conditions for the inner problem optimum

con(i) ..  b(i) =G= E(i)*x + sum {j, A(i,j)*y(j)};
kt(j)  ..  c(j) + sum {i, u(i)*A(i,j)} =E= 0;

MODEL CW90 / ob, con.u, kt.y /;

SOLVE CW90 USING MPEC MINIMIZING z;
