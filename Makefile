dcs: CC = gcc
dcs: SOURCES = main.c miniMaxDFS.c pawnsSequentalDFS.c 
dcs: HEADER = functions.h structs.h dfs.h
dcs: EXTRA = $(HEADER)
dcs: FLAGS = -O3
dcs: OUT = comp/dcs
dcs: build

dct: CC = gcc
dct: SOURCES = main.c miniMaxDFS.c pawnsThreadedDFS.c
dct: HEADER = functions.h structs.h dfs.h
dct: EXTRA = $(HEADER)
dct: FLAGS = -O3 -fopenmp
dct: OUT = comp/dct
dct: build

bcs: CC = gcc
bcs: SOURCES = main.c pawnsBFS.c forwardBSF.c scoreBSF.c backwardBSF.c
bcs: HEADER = functions.h structs.h bfs.h
bcs: EXTRA = $(HEADER)
bcs: FLAGS = -O3
bcs: OUT = comp/bcs
bcs: build

bct: CC = gcc
bct: SOURCES = main.c pawnsBFS.c forwardBSF.c scoreBSF.c backwardBSF.c
bct: HEADER = functions.h structs.h bfs.h
bct: EXTRA = $(HEADER)
bct: FLAGS = -O3 -fopenmp
bct: OUT = comp/bct
bct: build

bg: CC = nvcc
bg: SOURCES = main.c pawnsBFS.c forwardBSF.cu scoreBSF.cu backwardBSF.cu
bg: HEADER = functions.h structs.h bfs.h
bg: FLAGS = -O3 -Xcompiler -O3 -DGPUBFS -DNVCC -arch=native
bg: OUT = comp/bg
bg: build

dgc: CC = nvcc
dgc: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.cu backwardBSF.c
dgc: HEADER = functions.h structs.h bfs.h
dgc: FLAGS = -O3 -Xcompiler -O3 -Xcompiler -fopenmp -DNVCC -arch=native
dgc: OUT = comp/dgc
dgc: build

time: TIME = time
time: test

test:
	make all
	$(TIME) comp/dcs 8
	$(TIME) comp/dct 8
	$(TIME) comp/bct 8
	$(TIME) comp/bct 8
	$(TIME) comp/bg  8

all:
	make dcs
	make dct
	make bcs
	make bct
	make bg

build $(SOURCES) $(HEADER):
	mkdir -p comp
	$(CC) $(FLAGS) $(SOURCES) $(EXTRA) -o $(OUT)