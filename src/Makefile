# $Id: src/Makefile,v since-2011f7d 2008/05/11 12:05:29 ygreks Exp $
#
# Compile SP-Forth for linux
# Need src/compile.ini with correct options

target: install

spf4.o: *.f compiler/*.f posix/*.f compile.ini
	make -C posix
	cd .. && echo "Wait a bit while compiling..." && ./spf4orig src/spf.f

spf4: spf4.o forth.ld
	gcc -v 2>&1 | grep -F --silent -- '--enable-default-pie' && gcc_nopie="-no-pie" ; \
	gcc -o $@ $< -Wl,forth.ld -ldl -lpthread -v -m32 -fno-pie $$gcc_nopie

install: spf4
	cp spf4 ..

clean:
	rm -f spf4.o
	make -C posix clean
