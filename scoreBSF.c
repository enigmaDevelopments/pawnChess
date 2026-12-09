#include "functions.h"
#include "bfs.h"
#ifdef _OPENMP
#include <omp.h>
#endif

int16_t* scorePass(struct Board* boards, int numBoards){
    int16_t* scores = malloc(sizeof(int16_t) * numBoards);
    #pragma omp parallel for simd schedule(static)
    for (int i = 0; i < numBoards; i++){
        scores[i] = completeGetScore(boards[i]);
    }
    return scores;
}