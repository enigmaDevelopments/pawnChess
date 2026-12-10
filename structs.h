#ifndef STRUCTS
#define STRUCTS
#include <stdint.h>
#include <stdbool.h>
struct Moves{
    uint64_t strightMoves;
    uint64_t leftMoves;
    uint64_t rightMoves;
};
struct Board{
    uint64_t p1;
    uint64_t p2;
};
struct AiOut
{
    uint16_t score;
    uint_fast8_t move;
};
#ifdef __NVCC__
    #define HD __host__ __device__
    #define BLOCK 256
    #define INDEX int idx = blockIdx.x * BLOCK + threadIdx.x;
    #define CHECKBOUNDS if (n<=idx) return;
    #define GETIDX INDEX CHECKBOUNDS
    #define GETBLOCKS int blocks = (numBoards + BLOCK - 1) / BLOCK; 
    #include <cuda_runtime.h>
#else
    #define HD 
#endif
#ifdef __CUDA_ARCH__
    #define POPCOUNT(a) (__popcll(a))
    #define CLZ(a) (__clzll(a))
    #define CTZ(a) (__ffsll(a)-1)
    #define GPU
    #undef CPU
    #define CONST __constant__
#else
    #define POPCOUNT(a) (__builtin_popcountll(a))
    #define CLZ(a) (__builtin_clzll(a))
    #define CTZ(a) (__builtin_ctzll(a))
    #undef GPU
    #define CPU
    #define CONST const
#endif
#endif