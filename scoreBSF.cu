#include "bfs.h"

__global__ void getScoresKernal(int16_t* scores, struct Board* boards, int n){
    GETIDX
    scores[idx] = completeGetScore(boards[idx]);
}

int16_t* scorePass(struct Board* boards, int numBoards, int depth, bool p1Turn){
    int16_t* scores;
    cudaMalloc((void**)&scores, sizeof(int16_t) * numBoards);
    GETBLOCKS
    getScoresKernal<<<blocks, BLOCK>>>(scores, boards, numBoards);
    return scores;
}