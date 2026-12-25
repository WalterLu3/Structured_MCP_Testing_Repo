*! title: Stackelberg game: firm 2 leads, firms 1 and 3 are price-taking followers
*! source: Adam Christensen, energy_markets_gams_emp (3_5_1_1.gms)
*! reference: Gabriel, Conejo, Fuller, Hobbs and Ruiz, Complementarity Modeling in Energy Markets, Springer (2013), Section 3.5.1.1
*! math-type: QPEC
*! tags: emp-vi
$title Stackelberg game: firm 2 leads, firms 1 and 3 are price-taking followers (Gabriel et al., Section 3.5.1.1)
* Testing repository version of 3_5_1_1.gms from Adam Christensen's EMP versions
* of the Chapter 3 examples of Gabriel et al., Complementarity Modeling in Energy
* Markets (https://github.com/boxblox/energy_markets_gams_emp, 2017), included with his permission.
* The EMP information is written in ReSHOP syntax (embeddedCode reshop) in place
* of the original's EMP info file, whose contents the comments below still show;
* option emp = reshop is needed for that syntax.
* Change (Michael Ferris, 2026-12-24): the original has the line PUT / 'vi demand q'
* commented out, so its demand row (=N=) belonged to no follower and q was a free
* variable of the leader, which could then set the followers' price. The line is
* restored here: q is the market quantity, a VI at the followers' level, as in the
* other examples. ReSHOP does not accept a subset in the leader's variable list, so
* the leader (isLeader = i2) is written with its element.

* -----------------------------------------------------------------------
* This code implements the example discussed in Section 3 of the book
* "Complementarity Modeling in Energy Markets" by Steven A. Gabriel et al.
* using EMP framework.
*
*  Example from Section 3.5.1.1 - Stackelberg MPEC with Firm 2 as the leader
*  Results roughly map to Table 3.5.
*
* -----------------------------------------------------------------------

$ONEMPTY

SET i 				"firms" 					/ i1, i2, i3 /;
SET b 				"production technology" 	/ b1, b2 /;
SET isFollower(i) 	"defines following agents" 	/ i1, i3 /;
SET isLeader(i)		"defines leader agents"	  	/ i2 /;


ALIAS(i,ii);
ALIAS(b,bb);


* -----------------------------------------------------------------------
* Define MACRO to store the result in the following PARAMETERs.
* -----------------------------------------------------------------------

SET fs "firm related solution" 	/ revenue, varcost, surplus /;
SET os "other solution" 		/ q, price, conspayment, conssurplus, totsurplus, socialwelfare /;

PARAMETER firm_x(*,i,b)      Level values of a solution x;
PARAMETER firm_sol(*,fs,i)   Firm related solution;
PARAMETER ot_sol(*,os)       Other solution;

$MACRO STORE(name) \
    firm_x(name,i,b) = x.l(i,b);                                        \
    ot_sol(name,'q') = sum(i, sum(b, x.l(i,b)));                        \
    ot_sol(name,'price') = alpha - beta*ot_sol(name,'q');               \
    ot_sol(name,'conspayment') = ot_sol(name,'q')*ot_sol(name,'price'); \
    ot_sol(name,'conssurplus') = alpha*ot_sol(name,'q') \
                                 - 0.5*beta*ot_sol(name,'q')**2 \
                                 - ot_sol(name,'conspayment');          \
    firm_sol(name,'revenue',i) = ot_sol(name,'price')*sum(b, x.l(i,b)); \
    firm_sol(name,'varcost',i) = sum(b, C(i,b)*x.l(i,b));               \
    firm_sol(name,'surplus',i) = firm_sol(name,'revenue',i) \
                                 - firm_sol(name,'varcost',i);          \
    ot_sol(name,'totsurplus') = sum(i, firm_sol(name,'surplus',i));     \
    ot_sol(name,'socialwelfare') = ot_sol(name,'conssurplus') \
                                   + ot_sol(name,'totsurplus')


* -----------------------------------------------------------------------
* Parameters and variables to define problems.
* -----------------------------------------------------------------------

TABLE C(i,b) variable costs
      b1      b2
i1    0.55    0.81
i2    0.62    1.25
i3    0.78    1.35
;


TABLE K(i,b) process capacities
      b1      b2
i1    21000   16000
i2    17000   22000
i3    18000   14000
;

PARAMETER alpha "inverse demand intercept" / 2.5 /;
PARAMETER beta  "inverse demand slope"     / 0.0000166666667 /;


POSITIVE VARIABLE x(i,b) "production by firm i from process b";
POSITIVE VARIABLE q      "demand quantity";

VARIABLE obj(i) 	"objective value of follower firm i";
VARIABLE leaderObj 	"objective value of leader";

* Capacity constraint
x.up(i,b) = K(i,b);



* -----------------------------------------------------------------------
* Define and solve a game where firm 2 is a Stackelberg Leader and
* firms 1 and 3 are price-takers (following agents).
* -----------------------------------------------------------------------

EQUATION objdef(i) 		"objective definition";
EQUATION demand        	"market demand";

objdef(i)..
    obj(i)$(isFollower(i)) + leaderObj$(isLeader(i))
	=E=
    (sum(b, C(i,b)*x(i,b) - (alpha - beta*sum((ii,bb), x(ii,bb)))*x(i,b)))$(isLeader(i))
	+ (sum(b, C(i,b)*x(i,b) - (alpha - beta*q)*x(i,b)))$(isFollower(i));


demand..
    q 
	- sum(i, sum(b, x(i,b)))
	=N=
	0;
	

MODEL stack / objdef, demand /;

embeddedCode reshop:
follower(isFollower): min obj(isFollower) x(isFollower,:) objdef(isFollower)
market: vi demand q
lower: Nash(follower(isFollower), market)
leader: min leaderObj x('i2',:) objdef('i2') lower
endEmbeddedCode



* -----------------------------------------------------------------------
* The contents of this empinfo file look like this:
* -----------------------------------------------------------------------
* bilevel x('i2','b1') x('i2','b2')
* min obj('i1') x('i1','b1') x('i1','b2') objdef('i1')
* min obj('i3') x('i3','b1') x('i3','b2') objdef('i3')
* -----------------------------------------------------------------------


* initial starting point
x.l(i,b) = 0;

* ReSHOP syntax needs the ReSHOP EMP solver (JAMS, the default, cannot read it):
option emp = reshop;

SOLVE stack using emp minimizing leaderObj;
STORE('stack');



* -----------------------------------------------------------------------
* Format and display solution in LST file.
* -----------------------------------------------------------------------

OPTION firm_x:0:1:2;
OPTION firm_sol:0:1:2;

DISPLAY firm_x, firm_sol;

