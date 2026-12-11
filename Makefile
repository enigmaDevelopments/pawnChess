RAM:= 60000000000 
VRAM:= 20000000000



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
bcs: FLAGS = -O3 -DMAXRAM=$(RAM) -DMAXVRAM=$(VRAM)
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
bg: FLAGS = -O3 -Xcompiler -O3 -DGPUBFS -DNVCC -arch=native -DMAXRAM=$(RAM) -DMAXVRAM=$(VRAM)
bg: OUT = comp/bg
bg: build

dgcs: CC = nvcc
dgcs: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.cu backwardBSF.c
dgcs: HEADER = functions.h structs.h bfs.h
dgcs: FLAGS = -O3 -Xcompiler -O3 -DNVCC -arch=native -DMAXRAM=$(RAM) -DMAXVRAM=$(VRAM) -DGETVALUES=1000000
dgcs: OUT = comp/dgcs
dgcs: build

dgct: CC = nvcc
dgct: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.cu backwardBSF.c
dgct: HEADER = functions.h structs.h bfs.h
dgct: FLAGS = -O3 -Xcompiler -O3 -Xcompiler -fopenmp -DNVCC -arch=native -DMAXRAM=$(RAM) -DMAXVRAM=$(VRAM) -DGETVALUES=1000000
dgct: OUT = comp/dgct
dgct: build

g: CC = nvcc
g: SOURCES = main.c pawnsBFS.c forwardBSF.cu miniMaxDFS.cu backwardBSF.cu
g: HEADER = functions.h structs.h bfs.h
g: FLAGS = -O3 -Xcompiler -O3 -DNVCC -arch=native -DGPUBFS -DMAXVRAM=$(VRAM) -DGETVALUES=1000000
g: OUT = comp/g
g: build

cs: CC = gcc
cs: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.c backwardBSF.c frounterDFS.c
cs: HEADER = functions.h structs.h bfs.h dfs.h
cs: FLAGS = -O3 -DMAXRAM=$(RAM) -DGETVALUES=$(VRAM)
cs: OUT = comp/cs
cs: build

ct: CC = gcc
ct: SOURCES = main.c pawnsBFS.c forwardBSF.c miniMaxDFS.c backwardBSF.c frounterDFS.c
ct: HEADER = functions.h structs.h bfs.h dfs.h
ct: FLAGS = -O3 -fopenmp -DMAXRAM=$(RAM) -DGETVALUES=1000000
ct: OUT = comp/ct
ct: build

time: TIME = time
time: test

fullTime:
	make all RAM=$(RAM) VRAM=$(VRAM)
	make partTime TIMESIZE=9
	make partTime TIMESIZE=14
partTime:
	time comp/dcs $(TIMESIZE)
	time comp/dct $(TIMESIZE)
	time comp/bcs $(TIMESIZE)
	time comp/bct $(TIMESIZE)
	time comp/bg  $(TIMESIZE)
	time comp/dgcs $(TIMESIZE)
	time comp/dgct $(TIMESIZE)
	time comp/g $(TIMESIZE)
	time comp/cs $(TIMESIZE)
	time comp/ct $(TIMESIZE)

test:
	make all RAM=$(RAM) VRAM=$(VRAM)
	$(TIME) comp/dcs 8
	$(TIME) comp/dct 8
	$(TIME) comp/bcs 8
	$(TIME) comp/bct 8
	$(TIME) comp/bg  8
	$(TIME) comp/dgcs 8
	$(TIME) comp/dgct 8
	$(TIME) comp/g 8
	$(TIME) comp/cs 8
	$(TIME) comp/ct 8

all:
	make dcs RAM=$(RAM) VRAM=$(VRAM)
	make dct RAM=$(RAM) VRAM=$(VRAM)
	make bcs RAM=$(RAM) VRAM=$(VRAM)
	make bct RAM=$(RAM) VRAM=$(VRAM)
	make bg RAM=$(RAM) VRAM=$(VRAM)
	make dgcs RAM=$(RAM) VRAM=$(VRAM)
	make dgct RAM=$(RAM) VRAM=$(VRAM)
	make g RAM=$(RAM) VRAM=$(VRAM)
	make cs RAM=$(RAM) VRAM=$(VRAM)
	make ct RAM=$(RAM) VRAM=$(VRAM)

build $(SOURCES) $(HEADER):
	mkdir -p comp
	$(CC) $(FLAGS) $(SOURCES) $(EXTRA) -o $(OUT)
