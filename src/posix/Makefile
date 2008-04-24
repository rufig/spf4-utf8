# $Id: src/posix/Makefile,v since-c3c1ac3 2008/04/20 15:32:03 ygreks Exp $
#
# generate platform-specific config file

config.auto.f: config.gen
		./$< > $@

# build with debug info just in case
config.gen: config.c
		gcc -Wall -Werror -O0 -g $< -o$@

clean:
		rm -f config.gen config.auto.f
