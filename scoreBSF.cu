#include "bfs.h"

__global__ void getScoresKernal(struct Board* boards, int n){
    GETIDX
    scores[idx] = completeGetScore(boards[idx]);
}

int16_t* scorePass(struct Board* boards, int numBoards){
    int16_t* scores;
    cudaMalloc(scores, sizeof(int16_t) * numBoards);
    GETBLOCKS
    getScoresKernal<<<blocks, BLOCK>>>(boards, numBoards);
    return scores;
}