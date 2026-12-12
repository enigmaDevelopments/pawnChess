use make followed by the program to build or make all to build all programs
you can run comp/(program name) (depth) to run a program or make test to compile and run all at depth 8
or you can run make partTest TIMESZE=(depth) to run all at a given depth.
pass arguments RAM and VRAM to choose your system ram and vram in bytes at compile time
a standerd pc should work for all programs but it is designed for a ststem with a rtx 4090 64 Gb of ddr5 ram and a ryson 9 x3d
run make test and check the socres only, do not check the moves as they can be different.
Keep note that bfs's will not report error when they run out of memory and will simply retunr the max depth they can, prosumably 8 or 9
it is assumed only nateral numbers will be used for depth
AI Use Statement: No AI was used to generate code, some ai was used to to help find bugs and check for correctness, but no generated code or vibe coded code was used in the project
