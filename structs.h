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
#if defined(__CUDACC__)
    #define H __host__
    #define D __device__
#else
    #define H 
    #define D 
#endif
#if defined(__CUDA_ARCH__)
    #define POPCOUNT(a) (__popcll(a))
    #define CLZ(a) (__clzll(a))
    #define CTZ(a) (__ffsll(a)-1)
#else
    #define POPCOUNT(a) (__builtin_popcountll(a))
    #define CLZ(a) (__builtin_clzll(a))
    #define CTZ(a) (__builtin_ctzll(a))
#endif
#endif