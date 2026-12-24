*! title: An equilibrium of two variational inequalities, written for EMP
*! source: testing repository (Cheng-Wei Lu); origin not recorded
*! math-type: AVI
*! tags: emp-vi, poly.txt
* genlingnep5: an equilibrium of two variational inequalities, written for EMP
* in ReSHOP syntax.
*   players: F = gradf, affine in x(i,j) >= 0, over the polyhedron cons(i,c);
*   market:  invdem determines the prices p(j), which enter gradf.
* Mathematically an AVI. Data are random: 300 players; seed 101; M = I - 0.5 superdiagonal - 0.8 on the fifth subdiagonal; p free; sparse start as in genlingnep3.
* Sets: i players, j goods (50), c constraints per player (40).
*
* ReSHOP syntax needs ReSHOP as the EMP solver (JAMS, the default, cannot read it),
* so the file selects it. The file also writes poly.txt, the polyhedral rows
* cons(i,c) named as in the MCP that ReSHOP generates (cons_<i>_<c>), for solvers
* that read the VI structure from a file, such as PATHVI (pathvi_filename poly.txt).

sets i players /1*300/;
sets j variables /1*50/;
set c constraints /1*40/;
alias (j,k);

option seed = 101;

variables p(j);
positive variables x(i,j);
equations gradf(i,j), cons(i,c), invdem(j);

parameter M(i,j,k), B(i,c,j), q(i,j), r(i,c), a(j), pcap;
$ontext
$gdxin vidata.gdx
$loadIdx Q, B, c, r
$gdxin
$offtext
M(i,j,j) = 1;
M(i,j,j+1) = -0.5;
M(i,j,j-5) = -0.8;
q(i,j) = -i.ord;
* B(i,c,j) = 1$(c.ord = j.ord);
B(i,c,j) = uniform(0,1);
x.l(i,j) = uniform(0,100)*1$(uniform(0,1) gt 0.2);
r(i,c) = sum(j, B(i,c,j)*x.l(i,j));
a(j) = uniform(0,0.1);
pcap = 0.5*smax(j, a(j)*sum(i, x.l(i,j)));
x.l(i,j) = 100;

gradf(i,j)..
  sum(k, M(i,j,k)*x(i,k)) + q(i,j) - p(j) =n= 0;

cons(i,c)..
  sum(j, B(i,c,j)*x(i,j)) =e= r(i,c) + 0.0*sum(j, p(j));

invdem(j)..
  p(j) =e= pcap - a(j)*sum(i, x(i,j));

model vi / gradf, cons, invdem /;

embeddedCode reshop:
market: vi invdem p
players: vi gradf x cons
equ: Nash(market, players)
endEmbeddedCode

option emp = reshop;

* Polyhedral rows of the generated MCP, by name, so their order does not matter.
file polystructure / 'poly.txt' /;
put polystructure;
loop((i,c), put 'cons_', i.tl:0, '_', c.tl:0 /;);
putclose polystructure;

vi.optfile=1;
solve vi using emp;
