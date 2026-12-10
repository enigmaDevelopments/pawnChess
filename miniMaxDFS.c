#include "functions.h"
#include "dfs.h"


int16_t miniMax (struct Board b, int16_t alpha, int16_t beta, int depth, bool p1Turn){
    int16_t score;
    if (p1Turn) {
        if (p2Win(b))
            return INT16_MIN;
        if (depth == 0) 
            return getScore(b);
        score = INT16_MIN;
        struct Moves m = getMovesP1(b);
        if (!(m.strightMoves | m.leftMoves | m.rightMoves))
            return 0;
        #pragma unroll
        for (uint_fast8_t i = 0; i < 3; i++){
            uint64_t *move = (uint64_t *)&m+i;
            while (*move){
                long long j = 1ULL << CTZ(*move);
                *move ^= j;
                int16_t newscore = miniMax(p1Move(i, j, b), alpha, beta, depth - 1, false);
                if (score < newscore){
                    score = newscore;
                    if (alpha < score){
                        alpha = score;
                        if (beta <= alpha)
                            return score;
                    }
                }
            }
        }
    } else {
        if (p1Win(b)) 
            return INT16_MAX;
        if (depth == 0) 
            return getScore(b);
        score = INT16_MAX;
        struct Moves m = getMovesP2(b);
        if (!(m.strightMoves | m.leftMoves | m.rightMoves))
            return 0;
        #pragma unroll
        for (uint_fast8_t i = 0; i < 3; i++){
            uint64_t *move = (uint64_t *)&m+i;
            while (*move) {
                long long j = 1ULL << CTZ(*move);
                *move ^= j;
                int16_t newscore = miniMax(p2Move(i, j, b), alpha, beta, depth - 1, true);
                
                if (newscore < score){
                    score = newscore;
                    if (score < beta){
                        beta = score;
                        if (beta <= alpha)
                            return score;
                    }
                }
            }  
        }
    }
    return score;
}