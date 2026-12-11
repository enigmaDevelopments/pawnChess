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
bcs: FLAGS = -O3 -DMAXRAM=10000000000 -DMAXVRAM=60000000000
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
bg: FLAGS = -O3 -Xcompiler -O3 -DGPUBFS -DNVCC -arch=native -DMAXRAM=10000000000 -DMAXVRAM=60000000000
bg: OUT = comp/bg
bg: build

dgcs: CC = nvcc
dgcs: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.cu backwardBSF.c
dgcs: HEADER = functions.h structs.h bfs.h
dgcs: FLAGS = -O3 -Xcompiler -O3 -DNVCC -arch=native -DMAXRAM=10000000000 -DMAXVRAM=60000000000 -DGETVALUES=1000000
dgcs: OUT = comp/dgcs
dgcs: build

dgct: CC = nvcc
dgct: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.cu backwardBSF.c
dgct: HEADER = functions.h structs.h bfs.h
dgct: FLAGS = -O3 -Xcompiler -O3 -Xcompiler -fopenmp -DNVCC -arch=native -DMAXRAM=10000000000 -DMAXVRAM=60000000000 -DGETVALUES=1000000
dgct: OUT = comp/dgct
dgct: build

g: CC = nvcc
g: SOURCES = main.c pawnsBFS.c forwardBSF.cu miniMaxDFS.cu backwardBSF.cu
g: HEADER = functions.h structs.h bfs.h
g: FLAGS = -O3 -Xcompiler -O3 -DNVCC -arch=native -DGPUBFS -DMAXVRAM=60000000000 -DGETVALUES=1000000
g: OUT = comp/g
g: build

cs: CC = gcc
cs: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.c backwardBSF.c frounterDFS.c
cs: HEADER = functions.h structs.h bfs.h dfs.h
cs: FLAGS = -O3 -DMAXRAM=10000000000 -DGETVALUES=1000000
cs: OUT = comp/cs
cs: build

ct: CC = gcc
ct: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.c backwardBSF.c frounterDFS.c
ct: HEADER = functions.h structs.h bfs.h dfs.h
ct: FLAGS = -O3 -fopenmp -DMAXRAM=10000000000 -DGETVALUES=1000000
ct: OUT = comp/ct
ct: build

time: TIME = time
time: test

test:
	make all
	$(TIME) comp/dcs 8
	$(TIME) comp/dct 8
	$(TIME) comp/bct 8
	$(TIME) comp/bct 8
	$(TIME) comp/bg  8
	$(TIME) comp/dgcs 8
	$(TIME) comp/dgct 8
	$(TIME) comp/g 8
	$(TIME) comp/cs 8
	$(TIME) comp/ct 8

all:
	make dcs
	make dct
	make bcs
	make bct
	make bg
	make dgcs
	make dgct
	make g
	make cs
	make ct

build $(SOURCES) $(HEADER):
	mkdir -p comp
	$(CC) $(FLAGS) $(SOURCES) $(EXTRA) -o $(OUT)