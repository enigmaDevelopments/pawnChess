#include "functions.h"
#include "bfs.h"

static inline int getMoveCounts(int i,struct Moves* moves, struct Board* boards, struct Moves (*operation)(struct Board)){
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

static inline void makeMovesP1(int d, int i, struct Moves* moves, struct Board* boards, struct Board* newBoards, int** moveCounts){
    {
        uint64_t con = moves[i].leftMoves | moves[i].strightMoves | moves[i].rightMoves;
        if (!con){
            newBoards[moveCounts[d][i]] = (struct Board){0x10000000ULL,0x1000000000ULL};
            return;
        }
        else if (con == 1){
            newBoards[moveCounts[d][i]] = boards[i];
            return;
        }
    }

    int offset = 0;
    #pragma unroll
    for (short j = 0; j < 3; j++){
        uint64_t *move = (uint64_t *)&moves[i] + j;
        while (*move){
            long long k = 1ULL << CTZ(*move);
            *move ^= k;
            if (j == 0){
                uint64_t newP1 = boards[i].p1 | k;
                newP1 ^= k >> 8;
                newBoards[moveCounts[d][i] + offset++] = (struct Board){newP1, boards[i].p2};
            }
            else if (j == 1){
                uint64_t newP1 = boards[i].p1 | k;
                newP1 ^= k >> 9;
                uint64_t newP2 = boards[i].p2 ^ k;
                newBoards[moveCounts[d][i] + offset++] = (struct Board){newP1, newP2};
            }
            else if (j == 2){
                uint64_t newP1 = boards[i].p1 | k;
                newP1 ^= k >> 7;
                uint64_t newP2 = boards[i].p2 ^ k;
                newBoards[moveCounts[d][i] + offset++] = (struct Board){newP1, newP2};
            }
        }
    }
}
static inline void makeMovesP2(int d, int i, struct Moves* moves, struct Board* boards, struct Board* newBoards, int** moveCounts){
    {
        uint64_t con = moves[i].leftMoves | moves[i].strightMoves | moves[i].rightMoves;
        if (!con){
            newBoards[moveCounts[d][i]] = (struct Board){0x10000000ULL,0x1000000000ULL};
            return;
        }
        else if (con == 0x8000000000000000ULL){
            newBoards[moveCounts[d][i]] = boards[i];
            return;
        }
    }
    int offset = 0;
    #pragma unroll
    for (short j = 0; j < 3; j++){
        uint64_t *move = (uint64_t *)&moves[i] + j;
        while (*move){
            long long k = 1ULL << CTZ(*move);
            *move ^= k;
            if (j == 0){
                uint64_t newP2 = boards[i].p2 | k;
                newP2 ^= k << 8;
                newBoards[moveCounts[d][i]+ offset++] = (struct Board){boards[i].p1, newP2};
            }
            else if (j == 1){
                uint64_t newP2 = boards[i].p2 | k;
                newP2 ^= k << 7;
                uint64_t newP1 = boards[i].p1 ^ k;
                newBoards[moveCounts[d][i]+ offset++] = (struct Board){newP1, newP2};
            }
            else if (j == 2){
                uint64_t newP2 = boards[i].p2 | k;
                newP2 ^= k << 9;
                uint64_t newP1 = boards[i].p1 ^ k;
                newBoards[moveCounts[d][i]+ offset++] = (struct Board){newP1, newP2};
            }
        }
    }
}