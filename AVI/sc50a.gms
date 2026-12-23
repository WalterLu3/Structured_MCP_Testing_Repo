*! title: LP sc50a from LINLib, written as an affine VI
*! source: LINLib (GAMS World), sc50a
*! tags: poly.txt
***********************************************
* written by GAMS/JAMS at 11/08/26 17:22:57
* for more information use JAMS option "Dict"
***********************************************

Variables  x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,x13,x14,x15,x16,x17,x18,x19
          ,x20,x21,x22,x23,x24,x25,x26,x27,x28,x29,x30,x31,x32,x33,x34,x35,x36
          ,x37,x38,x39,x40,x41,x42,x43,x44,x45,x46,x47,x48,u49,u50,u51,u52,u53
          ,u54,u55,u56,u57,u58,u59,u60,u61,u62,u63,u64,u65,u66,u67,u68,u69,u70
          ,u71,u72,u73,u74,u75,u76,u77,u78,u79,u80,u81,u82,u83,u84,u85,u86,u87
          ,u88,u89,u90,u91,u92,u93,u94,u95,u96,u97;

Negative Variables  u49,u50,u51,u52,u53,u54,u55,u56,u57,u58,u59,u60,u61,u62
          ,u63,u64,u65,u66,u67,u68,u69,u70,u71,u72,u73,u74,u75,u76,u77;

Positive Variables  x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11,x12,x13,x14,x15,x16,x17
          ,x18,x19,x20,x21,x22,x23,x24,x25,x26,x27,x28,x29,x30,x31,x32,x33,x34
          ,x35,x36,x37,x38,x39,x40,x41,x42,x43,x44,x45,x46,x47,x48;

Equations  e1,e2,e3,e4,e5,e6,e7,e8,e9,e10,e11,e12,e13,e14,e15,e16,e17,e18,e19
          ,e20,e21,e22,e23,e24,e25,e26,e27,e28,e29,e30,e31,e32,e33,e34,e35,e36
          ,e37,e38,e39,e40,e41,e42,e43,e44,e45,e46,e47,e48,e49,e50,e51,e52,e53
          ,e54,e55,e56,e57,e58,e59,e60,e61,e62,e63,e64,e65,e66,e67,e68,e69,e70
          ,e71,e72,e73,e74,e75,e76,e77,e78,e79,e80,e81,e82,e83,e84,e85,e86,e87
          ,e88,e89,e90,e91,e92,e93,e94,e95,e96,e97;


e1..    eps*x1 - 2*u49 - u50 + u79 =N= 0;

e2..    eps*x2 - u49 - 2*u50 + u80 =N= 0;

e3..    eps*x3 - 1.5*u49 - 1.5*u50 + u81 =N= 0;

e4..    eps*x4 - u78 - 1.1*u82 =N= 1;

e5..    eps*x5 - u56 + u78 - u83 =N= 0;

e6..    eps*x6 + u51 - u79 + u84 =N= 0;

e7..    eps*x7 + u52 - u80 + u85 =N= 0;

e8..    eps*x8 + u53 - u81 + u86 =N= 0;

e9..    eps*x9 - u51 + u54 =N= 0;

e10..    eps*x10 - u52 + u55 =N= 0;

e11..    eps*x11 - u53 + u56 =N= 0;

e12..    eps*x12 - 2*u54 - u55 + u84 =N= 0;

e13..    eps*x13 - u54 - 2*u55 + u85 =N= 0;

e14..    eps*x14 - 1.5*u54 - 1.5*u55 + u86 =N= 0;

e15..    eps*x15 + u82 - u83 - 1.1*u87 =N= 0;

e16..    eps*x16 - u62 + u83 - u88 =N= 0;

e17..    eps*x17 + u57 - u84 + u89 =N= 0;

e18..    eps*x18 + u58 - u85 + u90 =N= 0;

e19..    eps*x19 + u59 - u86 + u91 =N= 0;

e20..    eps*x20 - u57 + u60 =N= 0;

e21..    eps*x21 - u58 + u61 =N= 0;

e22..    eps*x22 - u59 + u62 =N= 0;

e23..    eps*x23 - 2*u60 - u61 + u89 =N= 0;

e24..    eps*x24 - u60 - 2*u61 + u90 =N= 0;

e25..    eps*x25 - 1.5*u60 - 1.5*u61 + u91 =N= 0;

e26..    eps*x26 + u87 - u88 - 1.1*u92 =N= 0;

e27..    eps*x27 - u68 + u88 - u93 =N= 0;

e28..    eps*x28 + u63 - u89 + u94 =N= 0;

e29..    eps*x29 + u64 - u90 + u95 =N= 0;

e30..    eps*x30 + u65 - u91 + u96 =N= 0;

e31..    eps*x31 - u63 + u66 =N= 0;

e32..    eps*x32 - u64 + u67 =N= 0;

e33..    eps*x33 - u65 + u68 =N= 0;

e34..    eps*x34 - 2*u66 - u67 + u94 =N= 0;

e35..    eps*x35 - u66 - 2*u67 + u95 =N= 0;

e36..    eps*x36 - 1.5*u66 - 1.5*u67 + u96 =N= 0;

e37..    eps*x37 + u92 - u93 - 1.1*u97 =N= 0;

e38..    eps*x38 - u74 + u93 =N= 0;

e39..    eps*x39 + u69 - u94 =N= 0;

e40..    eps*x40 + u70 - u95 =N= 0;

e41..    eps*x41 + u71 - u96 =N= 0;

e42..    eps*x42 - u69 + u72 =N= 0;

e43..    eps*x43 - u70 + u73 =N= 0;

e44..    eps*x44 - u71 + u74 =N= 0;

e45..    eps*x45 - 2*u72 - u73 + 0.8*u75 - 0.1*u76 =N= 0;

e46..    eps*x46 - u72 - 2*u73 - 0.1*u75 + 0.8*u76 =N= 0;

e47..    eps*x47 - 1.5*u72 - 1.5*u73 - 0.15*u75 - 0.15*u76 + u77 =N= 0;

e48..    eps*x48 - u77 + u97 =N= 0;

e49..    2*x1 + x2 + 1.5*x3 =L= 170;

e50..    x1 + 2*x2 + 1.5*x3 =L= 130;

e51..  - x6 + x9 =L= 0;

e52..  - x7 + x10 =L= 0;

e53..  - x8 + x11 =L= 0;

e54..  - x9 + 2*x12 + x13 + 1.5*x14 =L= 170;

e55..  - x10 + x12 + 2*x13 + 1.5*x14 =L= 130;

e56..    x5 - x11 =L= 0;

e57..  - x17 + x20 =L= 0;

e58..  - x18 + x21 =L= 0;

e59..  - x19 + x22 =L= 0;

e60..  - x20 + 2*x23 + x24 + 1.5*x25 =L= 170;

e61..  - x21 + x23 + 2*x24 + 1.5*x25 =L= 130;

e62..    x16 - x22 =L= 0;

e63..  - x28 + x31 =L= 0;

e64..  - x29 + x32 =L= 0;

e65..  - x30 + x33 =L= 0;

e66..  - x31 + 2*x34 + x35 + 1.5*x36 =L= 170;

e67..  - x32 + x34 + 2*x35 + 1.5*x36 =L= 130;

e68..    x27 - x33 =L= 0;

e69..  - x39 + x42 =L= 0;

e70..  - x40 + x43 =L= 0;

e71..  - x41 + x44 =L= 0;

e72..  - x42 + 2*x45 + x46 + 1.5*x47 =L= 170;

e73..  - x43 + x45 + 2*x46 + 1.5*x47 =L= 130;

e74..    x38 - x44 =L= 0;

e75..  - 0.8*x45 + 0.1*x46 + 0.15*x47 =L= 0;

e76..    0.1*x45 - 0.8*x46 + 0.15*x47 =L= 0;

e77..  - x47 + x48 =L= 0;

e78..    x4 - x5 =E= 0;

e79..  - x1 + x6 =E= 0;

e80..  - x2 + x7 =E= 0;

e81..  - x3 + x8 =E= 0;

e82..    1.1*x4 - x15 =E= 0;

e83..    x5 + x15 - x16 =E= 0;

e84..  - x6 - x12 + x17 =E= 0;

e85..  - x7 - x13 + x18 =E= 0;

e86..  - x8 - x14 + x19 =E= 0;

e87..    1.1*x15 - x26 =E= 0;

e88..    x16 + x26 - x27 =E= 0;

e89..  - x17 - x23 + x28 =E= 0;

e90..  - x18 - x24 + x29 =E= 0;

e91..  - x19 - x25 + x30 =E= 0;

e92..    1.1*x26 - x37 =E= 0;

e93..    x27 + x37 - x38 =E= 0;

e94..  - x28 - x34 + x39 =E= 0;

e95..  - x29 - x35 + x40 =E= 0;

e96..  - x30 - x36 + x41 =E= 0;

e97..    1.1*x37 - x48 =E= 0;

Model m / e1.x1,e2.x2,e3.x3,e4.x4,e5.x5,e6.x6,e7.x7,e8.x8,e9.x9,e10.x10
         ,e11.x11,e12.x12,e13.x13,e14.x14,e15.x15,e16.x16,e17.x17,e18.x18
         ,e19.x19,e20.x20,e21.x21,e22.x22,e23.x23,e24.x24,e25.x25,e26.x26
         ,e27.x27,e28.x28,e29.x29,e30.x30,e31.x31,e32.x32,e33.x33,e34.x34
         ,e35.x35,e36.x36,e37.x37,e38.x38,e39.x39,e40.x40,e41.x41,e42.x42
         ,e43.x43,e44.x44,e45.x45,e46.x46,e47.x47,e48.x48,e49.u49,e50.u50
         ,e51.u51,e52.u52,e53.u53,e54.u54,e55.u55,e56.u56,e57.u57,e58.u58
         ,e59.u59,e60.u60,e61.u61,e62.u62,e63.u63,e64.u64,e65.u65,e66.u66
         ,e67.u67,e68.u68,e69.u69,e70.u70,e71.u71,e72.u72,e73.u73,e74.u74
         ,e75.u75,e76.u76,e77.u77,e78.u78,e79.u79,e80.u80,e81.u81,e82.u82
         ,e83.u83,e84.u84,e85.u85,e86.u86,e87.u87,e88.u88,e89.u89,e90.u90
         ,e91.u91,e92.u92,e93.u93,e94.u94,e95.u95,e96.u96,e97.u97 /;

m.limrow=0; m.limcol=0;

* Regenerate this instance's polyhedral row information before solving.
File linlibPolyFile / 'poly.txt' /;
linlibPolyFile.pc = 2;
Scalar linlibPolyRow;
put linlibPolyFile;
for (linlibPolyRow = 49 to 97,
    put 'e' linlibPolyRow:0:0 /;
);
putclose linlibPolyFile '';

Solve m using MCP;
