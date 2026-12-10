#include "functions.h"
#include "bfs.h"

int16_t* scorePass(struct Board* boards, int numBoards, int depth, bool p1Turn){
    int16_t* scores = malloc(sizeof(int16_t) * numBoards);
    #pragma omp parallel for simd schedule(static)
    for (int i = 0; i < numBoards; i++)
        scores[i] = completeGetScore(boards[i]);
    return scores;
}