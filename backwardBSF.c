#include "functions.h"
#include "bfs.h"

int16_t backwardPass(int16_t** scoresPtr, int** moveCounts, int* moveCountsCount, int depth, bool p1Turn){
    int16_t* lastScores = *scoresPtr;
    int16_t* scores;

    for (int i = depth-1; 0 <= i; i--){
        p1Turn = !p1Turn;
        #ifdef _OPENMP
            scores = malloc(sizeof(int16_t) * moveCountsCount[i]);
            if (moveCountsCount[i] <= omp_get_num_threads())
                omp_set_schedule(omp_sched_static, 1);
            else
                omp_set_schedule(omp_sched_guided, 0);

        #else
            scores = (int16_t*) moveCounts[i];
        #endif
        if (p1Turn)
            #pragma omp parallel for if (moveCountsCount[i] != 1) schedule(runtime)
            for (int j = 0;  j < moveCountsCount[i]; j++)
                scores[j] = maximize(i, j, moveCounts, lastScores);
        else{
            #pragma omp parallel for if (moveCountsCount[i] != 1) schedule(runtime)
            for (int j = 0;  j < moveCountsCount[i]; j++)
                scores[j] = minimize(i,j, moveCounts, lastScores);
        }
        #ifdef _OPENMP
            free(moveCounts[i]);
        #endif
        if (i != 0){
            free(lastScores);
            lastScores = scores;
        }
    }
    *scoresPtr = lastScores;
    int16_t output = scores[0];
    free(scores);
    return output;
}