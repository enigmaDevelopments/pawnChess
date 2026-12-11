#include "bfs.h"
#include "dfs.h"

int16_t* scorePass(struct Board* boards, int numBoards, int depth, bool p1Turn){
    int16_t* out = malloc(sizeof(int16_t)*numBoards);
    #pragma omp parallel for schedule(guided)
    for (int i = 0; i < numBoards; i++)
        out[i] = miniMax(boards[i], INT16_MIN, INT16_MAX, depth, p1Turn);
    return out;
}