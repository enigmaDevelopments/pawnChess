#include "functions.h"
#include <time.h>

int main(int argc, char *argv[])
{
    struct timespec start, end;
    
    clock_gettime(CLOCK_MONOTONIC, &start);
    if (argc < 2)
        return 1;
    int depth = atoi(argv[1]);
    struct Board b = {0x000000000000FFFF, 0xFFFF000000000000};
    struct AiOut aiResult = Ai(b, depth);
    clock_gettime(CLOCK_MONOTONIC, &end);
    double elapsed = (end.tv_sec - start.tv_sec) + (end.tv_nsec - start.tv_nsec) / 1e9;
    printf("Elapsed time: %.6f seconds\n", elapsed);
    printf("Score: %hu\n", aiResult.score);
    printf("Move: %hhu\n", aiResult.move);
}