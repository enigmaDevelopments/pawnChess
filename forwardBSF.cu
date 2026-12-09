#include "bfs.h"
#include <thrust/scan.h>
#include <thrust/execution_policy.h>

#define BLOCK 256

__global__ void moveCountsKernalP1(struct Moves* moves, struct Board* boards, int* moveCountsD, int n){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (n < idx)
        return;
    if (idx == 0)
        moveCountsD[0] = 0;
    moveCountsD[idx+1] = getMoveCounts(idx, moves, boards, getMovesP1);
}
__global__ void moveCountsKernalP1(struct Moves* moves, struct Board* boards, int* moveCountsD, int n){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (n < idx)
        return;
    if (idx == 0)
        moveCountsD[0] = 0;
    moveCountsD[idx+1] = getMoveCounts(idx, moves, boards, getMovesP2);
}
__global__ void makeMovesKernalP1(struct Moves* moves, struct Board* boards,struct Board* newBoards, int* moveCountsD, int n){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (n < idx)
        return;
    makeMovesP1(moves[idx], boards[idx], newBoards, moveCountsD[idx]);
}
__global__ void makeMovesKernalP1(struct Moves* moves, struct Board* boards,struct Board* newBoards, int* moveCountsD, int n){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (n < idx)
        return;
    makeMovesP1(moves[idx], boards[idx], newBoards, moveCountsD[idx]);
}
__global__ void makeMovesKernalP2(struct Moves* moves, struct Board* boards,struct Board* newBoards, int* moveCountsD, int n){
    int idx = blockIdx.x * blockDim.x + threadIdx.x;
    if (n < idx)
        return;
    makeMovesP2(moves[idx], boards[idx], newBoards, moveCountsD[idx]);
}

void forwardPass(struct Board** boardsPtr,int** moveCounts,int* moveCountsCount,int numBoards, int* depthPtr, bool p1Turn, int maxSize){
    struct Board* boards = *boardsPtr;
    struct Moves* moves;


    int d = 0;
    for (; d < *depthPtr; d++){
        cudaMalloc(moves, sizeof(struct Moves) * numBoards);
        cudaMalloc(moveCounts[d], sizeof(int) * (numBoards+1));
        int blocks = (numBoards + BLOCK - 1) / BLOCK;
        
        if (p1Turn)
            moveCountsKernalP1<<<blocks, BLOCK>>>(moves, boards, moveCounts[d], numBoards);
        else
            moveCountsKernalP2<<<blocks, BLOCK>>>(moves, boards, moveCounts[d], numBoards);

        thrust::inclusive_scan(thrust::cuda::par,moveCounts[d],moveCounts[d]+n+1,moveCountsD);
        cudaMemcpy(&moveCountsCount[d+1], &moveCounts[d][numBoards], sizeof(int), cudaMemcpyDeviceToHost);
        int size = moveCounts[d][numBoards];
        if (maxSize < moveCountsCount[d+1])
            break;
        struct Board* newBoards; 
        cudaMalloc(newBoards, sizeof(struct Board) * moveCountsCount[d+1]);

        int blocks = (n + BLOCK - 1) / BLOCK;
        if (p1Turn)
            makeMovesKernalP1<<<blocks, BLOCK>>>(moves, boards, newBoards, moveCounts[d], numBoards);
        else
            makeMovesKernalP2<<<blocks, BLOCK>>>(moves, boards, newBoards, moveCounts[d], numBoards);

        cudaFree(moves);
        numBoards = moveCountsCount[d+1];
        p1Turn = !p1Turn;
        cudaFree(boards);
        boards = newBoards;
    }
    *boardsPtr = boards;
    *depthPtr = d;
}