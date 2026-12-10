#include "functions.h"
#include "dfs.h"


struct AiOut Ai (struct Board b, int depth){
    int16_t score = INT16_MIN;
    uint_fast8_t bestMoves[64];
    int bestMoveCount = 0;
    struct Moves m = getMovesP1(b);
    for (uint_fast8_t i = 0; i < 3; i++){
        uint64_t *move = (uint64_t *)&m+i;
        while (*move) {
            long long j = 1ULL << CTZ(*move);
            *move ^= j;
            int16_t newscore = miniMax(p1Move(i, j, b), INT16_MIN, INT16_MAX, depth - 1, false);

            if (score < newscore){
                score = newscore;
                bestMoveCount = 1;
                bestMoves[0] = CTZ(j) * 3 + i;
            }
            else if (score == newscore)
                bestMoves[bestMoveCount++] = CTZ(j) * 3 + i;

        }
    }

    return (struct AiOut){score, bestMoves[rand() % bestMoveCount]};
}