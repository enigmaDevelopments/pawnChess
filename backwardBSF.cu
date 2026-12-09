#include "functions.h"
#include "bfs.h"


__global__ void maximizeKernal(int16_t* scores, int16_t* lastScores, int* moveCountsD, int n){
    GETIDX
    scores[idx] = maximize(idx, moveCountsD, lastScores);
}
__global__ void minimizeKernal(int16_t* scores, int16_t* lastScores,int* moveCountsD, int n){
    GETIDX
    scores[idx] = minimize(idx, moveCountsD, lastScores);
}

int16_t backwardPass(int16_t** scoresPtr, int** moveCounts, int* moveCountsCount, int depth, bool p1Turn){
    int16_t* lastScores = *scoresPtr;
    int16_t* scores;

    for (int i = depth-1; 0 <= i; i--){
        int numBoards = moveCountsCount[i];
        cudaMalloc((void**)&scores, sizeof(int16_t) * numBoards);
        GETBLOCKS
        p1Turn = !p1Turn;
        if (p1Turn)
            maximizeKernal<<<blocks, BLOCK>>>(scores, lastScores, moveCounts[i], numBoards);
        else
            minimizeKernal<<<blocks, BLOCK>>>(scores, lastScores, moveCounts[i], numBoards);
        cudaFree(moveCounts[i]);
        if (i != 0){
            cudaFree(lastScores);
            lastScores = scores;
        }
    }
    *scoresPtr = (int16_t*)malloc(moveCountsCount[1] * sizeof(int16_t));
    cudaMemcpy(*scoresPtr, lastScores, moveCountsCount[1] * sizeof(int16_t), cudaMemcpyDeviceToHost);
    int16_t output;
    cudaMemcpy(&output, scores, sizeof(int16_t), cudaMemcpyDeviceToHost);
    cudaFree(scores);
    return output;
}