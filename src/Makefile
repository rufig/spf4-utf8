# $Id: src/Makefile,v since-2011f7d 2008/05/11 12:05:29 ygreks Exp $

target: install

spf4.o: *.f compiler/*.f posix/*.f
	make -C posix
	cd .. && echo "Wait a bit while compiling..." && ./spf4orig src/spf.f

spf4: spf4.o
	gcc -o $@ $< -Wl,forth.ld -ldl -lpthread -v
#	cc $< -ldl -lpthread -D_REENTRANT -Xlinker -Tdefault.ld -Xlinker -Tforth.ld -v

install: spf4
	cp spf4 ..

clean:
	rm spf4.o
	make -C posix clean
