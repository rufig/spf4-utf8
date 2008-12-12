\ $Id: devel/~ygrek/lib/list/all.f,v since-5e58f5f 2008/12/09 21:26:59 ygreks Exp $

REQUIRE [UNDEFINED] lib/include/tools.f

REQUIRE list ~ygrek/lib/list/core.f
REQUIRE list-ext ~ygrek/lib/list/ext.f
REQUIRE list-sort ~ygrek/lib/list/sort.f
REQUIRE list-make ~ygrek/lib/list/make.f

[UNDEFINED] list-all [IF]
0 CONSTANT list-all
[THEN]
