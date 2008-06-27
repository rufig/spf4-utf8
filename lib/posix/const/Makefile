# $Id: lib/posix/const/Makefile,v since-e9ee80e 2008/06/27 13:22:12 ygreks Exp $

target: linux.const clean

%.auto.f: %.gen
		./$< > $@

consts.gen: consts.c
		gcc -Wall -Werror $< -o$@

linux.const: consts.auto.f compile.f
		spf compile.f

clean:
		rm -f consts.gen consts.auto.f
