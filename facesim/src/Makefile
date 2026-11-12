PREFIX		:= ${PARSECDIR}/facesim/build/${PLATFORM}/${USAGE}
BINARY		:= facesim

ifdef version
	ifeq "$(version)" "pthreads"
		CXXFLAGS+=-DENABLE_PTHREADS	
	endif

	ifeq "$(version)" "serial"
		CXXFLAGS+=-DNEW_SERIAL_IMPLEMENTATIOM	
	endif
endif

all:
	$(MAKE) -C TaskQ/lib all -j$(JOBS)
	$(MAKE) -C Benchmarks/facesim -j$(JOBS)

install:
	mkdir -p $(PREFIX)/bin
	cp -f Benchmarks/facesim/$(BINARY) $(PREFIX)/bin/$(BINARY)-$(VERSION)

