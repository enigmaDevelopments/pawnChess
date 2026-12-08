#include "functions.h"
#include "bfs.h"
#include "forwardBFS.h"
#ifdef _OPENMP
#include <omp.h>
#endif


void forwardPass(struct Board** boardsPtr,int** moveCounts,int* moveCountsCount,int numBoards,int depth, bool p1Turn){
    struct Board* boards = *boardsPtr;
    struct Moves* moves;
    moveCounts[0] = malloc(sizeof(int) * 2);

    for (int d = 0; d < depth; d++){
        moves = (struct Moves*) malloc(sizeof(struct Moves) * numBoards);
        moveCounts[d] = malloc(sizeof(int) * (numBoards+1));
        {
            moveCounts[d][0] = 0;
            int prefix = 0;
            int count;
            if (p1Turn)
                #pragma omp parallel for simd reduction(inscan, +:prefix) private(count) if (numBoards != 1)
                for (int i = 0; i < numBoards; i++){
                    count = getMoveCounts(i, moves, boards, getMovesP1);
                    prefix += count;
                    #pragma omp scan inclusive(prefix)
                    moveCounts[d][i+1] = prefix;
                }
            else
                #pragma omp parallel for simd reduction(inscan, +:prefix) private(count) if (numBoards != 1)
                for (int i = 0; i < numBoards; i++){
                    count = getMoveCounts(i, moves, boards, getMovesP2);
                    prefix += count;
                    #pragma omp scan inclusive(prefix)
                    moveCounts[d][i+1] = prefix;   
                }
        }

        moveCountsCount[d+1] = moveCounts[d][numBoards];
        struct Board* newBoards = malloc(sizeof(struct Board) * moveCountsCount[d+1]);
        #ifdef _OPENMP
            if (numBoards < 1024 * (omp_get_num_threads()+2))
                omp_set_schedule(omp_sched_static, 0);
            else
               omp_set_schedule(omp_sched_dynamic, 1024);
        #endif
        if (p1Turn)
            #pragma omp parallel for if (numBoards != 1) schedule(runtime)
            for (int i = 0; i < numBoards; i++)
                makeMovesP1(d, i, moves, boards, newBoards, moveCounts);
        else
            #pragma omp parallel for if (numBoards != 1) schedule(runtime)
            for (int i = 0; i < numBoards; i++)
               makeMovesP2(d, i, moves, boards, newBoards, moveCounts);

        free(moves);
        numBoards = moveCountsCount[d+1];
        p1Turn = !p1Turn;
        free(boards);
        boards = newBoards;
    }
    *boardsPtr = boards;
}