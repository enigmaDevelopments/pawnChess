#ifndef BFS
#define BFS
#include "functions.h"

#ifdef __cplusplus
extern "C" {
#endif
    void forwardPass(struct Board** boardsPtr,int** moveCounts,int* moveCountsCount,int numBoards, int* depthPtr, bool p1Turn, int maxSize);
    int16_t* scorePass(struct Board* boards, int numBoards, int depth, bool p1Turn);
    int16_t backwardPass(int16_t** scoresPtr, int** moveCounts, int* moveCountsCount, int depth, bool p1Turn);
#ifdef __cplusplus
}
#endif

#ifndef MAXRAM
#define MAXRAM UINT64_MAX
#endif
#ifndef MAXVRAM
#define MAXVRAM UINT64_MAX
#endif
#ifndef GETVALUES
#define GETVALUES UINT64_MAX
#endif
#define MIN2(a, b) (((a) < (b)) ? (a) : (b))
#define MIN3(a, b, c) MIN2(MIN2((a), (b)), (c))
#define MAXITEMS MIN3(MAXRAM/20,MAXVRAM/20,GETVALUES)

HD static inline int getMoveCounts(int i,struct Moves* moves, struct Board* boards, struct Moves (*operation)(struct Board)){
    int count;
    if (p1Win(boards[i]) | p2Win(boards[i]))
        moves[i] = (struct Moves) {0, 0, 1};
    else
        moves[i] = operation(boards[i]);
    count = POPCOUNT(moves[i].strightMoves) + POPCOUNT(moves[i].leftMoves) + POPCOUNT(moves[i].rightMoves);
    if (count == 0)
        count = 1;
    return count;  
}

HD static inline void makeMovesP1(struct Moves moves, struct Board board, struct Board* newBoards, int moveCount){
    {
        uint64_t con = moves.leftMoves | moves.strightMoves | moves.rightMoves;
        if (!con){
            newBoards[moveCount] = (struct Board){0x10000000ULL,0x1000000000ULL};
            return;
        }
        else if (con == 1){
            newBoards[moveCount] = board;
            return;
        }
    }

    int offset = 0;
    #pragma unroll
    for (uint_fast8_t j = 0; j < 3; j++){
        uint64_t *move = (uint64_t *)&moves + j;
        while (*move){
            long long k = 1ULL << CTZ(*move);
            *move ^= k;
            newBoards[moveCount + offset++] = p1Move(j, k, board);
        }
    }
}
HD static inline void makeMovesP2(struct Moves moves, struct Board board, struct Board* newBoards, int moveCount){
    {
        uint64_t con = moves.leftMoves | moves.strightMoves | moves.rightMoves;
        if (!con){
            newBoards[moveCount] = (struct Board){0x10000000ULL,0x1000000000ULL};
            return;
        }
        else if (con == 0x8000000000000000ULL){
            newBoards[moveCount] = board;
            return;
        }
    }
    int offset = 0;
    #pragma unroll
    for (uint_fast8_t j = 0; j < 3; j++){
        uint64_t *move = (uint64_t *)&moves + j;
        while (*move){
            long long k = 1ULL << CTZ(*move);
            *move ^= k;
            newBoards[moveCount + offset++] = p2Move(j, k, board);
        }
    }
}

HD static inline int16_t maximize(int j, int* moveCountsD, int16_t* lastScores){
    int16_t localMax = INT16_MIN;
    #ifdef CPU
        #pragma omp simd reduction(max:localMax)
    #endif
    for (int k = moveCountsD[j]; k < moveCountsD[j+1]; k++)
        if (localMax < lastScores[k])
            localMax = lastScores[k];
    return localMax;
}
HD static inline int16_t minimize(int j, int* moveCountsD,  int16_t* lastScores){
    int16_t localMin = INT16_MAX;
    #ifdef CPU
        #pragma omp simd reduction(min:localMin)
    #endif
    for (int k = moveCountsD[j]; k < moveCountsD[j+1]; k++){
        if (lastScores[k] < localMin)
            localMin = lastScores[k];
    }
    return localMin;
}
#endif