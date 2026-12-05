#include "functions.h"
#include "bfs.h"

void alphaBeta(struct Board* b,int** moveCount,int* moveCountCount, int depth, bool p1Turn){
    uint8_t** alphas = malloc(sizeof(*uint8_t) * depth);
    uint8_t** betas = malloc(sizeof(*uint8_t) * depth);

    alphas[depth-1] = malloc(sizeof(uint8_t) * moveCountCount[depth-1]);
    betas[depth-1] = malloc(sizeof(uint8_t) * moveCountCount[depth-1]);
    for(int i = 0; i< moveCount i++){
        if (p1Win(b[i])){
            alphas[depth-1][i] = betas[i] = 2;
            continue;
        }
        else if (p2Win(b[i])){
            alphas[depth-1][i] = betas[i] = 0;
            continue;
        }
        struct Moves m = p1Turn? getMovesP1(b[i]): getMovesP2(b[i]);
        if (m.strightMoves | m.leftMoves | m.rightMoves){
            alphas[depth-1][i] = 0;
            betas[depth-1][i] = 3;
        }
        else
            alphas[depth-1][i] = betas[depth-1][i] = 1;
    }
    for(int d = depth-2; 0 <= d; d--){
        p1Turn = !p1Turn;
        alphas[d] = malloc(sizeof(uint8_t) * moveCountCount[depth-1]);
        betas[d] = malloc(sizeof(uint8_t) * moveCountCount[depth-1]);
        if (p1Turn){
            for (int i = 0; i< moveCountCount[d]){
                uint8_t alpha = 0;
                for (int j = moveCounts[d][i]; j < moveCounts[d][i+1]; j++)
                    if (alpha < alphas[d+1][i])
                        alpha = alphas[d+1][i];
                alphas[d][i] = alpha;
            }
        }
        else {
            for (int i = 0; i< moveCountCount[d]){
                uint8_t beta = 0;
                for (int j = moveCounts[d][i]; j < moveCounts[d][i+1]; j++)
                    if (betas[d+1][i] < beta)
                        beta = betas[d+1][i];
                betas[d][i] = beta;
            }
        }
    }
}