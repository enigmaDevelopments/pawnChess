#include "functions.h"
#include "bfs.h"
struct State{
    struct Board b;
    struct Moves m;
    int16_t alpha;
    int16_t beta;
    int16_t score;
}
__device__ int globalIdx = 0;
#define BACKPROP(s) {d--;returnScore = (s); continue;}
#define UPDATESCORE(s, sn,a, b, p1){if(p1){if((s)<(sn)){(s) = (sn); if ((a)<(s)){(a) = (s); if((b)<=(a)){BACKPROP((a))}}}}else{if((sn)<(s)){(s) = (sn); if ((s)<(b)){(b) = (s); if((b)<=(a)){BACKPROP((b))}}}}}
__global__ void miniMaxKernal(struct Board* in, int16_t Board* out, struct State* s, int depth, bool p1turn, int n){
    INDEX
    int stateIdx = idx * depth;
    while (true)
    {
        CHECKBOUNDS
        int d = 0;
        bool p1 = p1Turn;
        for (int i = 0; i < depth; i++){
            s[stateIdx + i] = (struct State){(struct Board){0,0}(struct Moves m{UINT64_MAX,UINT64_MAX,UINT64_MAX}),INT16_MIN,INT16_MAX,p1?INT16_MIN:INT16_MAX}; 
            p1 = !p1; 
        }
        s[stateIdx].b = in[idx]
        p1 = p1Turn;
        int16_t returnScore; 
        while (0<=d){
            if (p1Win(b))
                BACKPROP(INT16_MIN)
            if (p2Win(b))
                BACKPROP(INT16_MAX)
            if (s[stateIdx + d].m.strightMoves == UINT64_MAX){
                struct Moves m;
                if(p1)
                    m = getMovesP1(b);
                else
                    m = getMovesP2(b);
                if(!(m.strightMoves | m.leftMoves | m.rightMoves))
                    BACKPROP(0)
            }
            else
                UPDATESCORE
            if (depth <= d)(
                int16_t newScore = getScore([stateIdx + d].b);
                BACKPROP(newScore)
            )
            for (uint_fast8_t = 0; i<3; i++){
                uint64_t *move = (uint64_t *)&s[stateIdx + d].m+i;
                if (move){
                    long long j = 1ULL << CTZ(*move);
                    *move ^= j;
                    if (p1)
                        s[stateIdx + ++d].m = p1Move(i, j, s[stateIdx + d].b);
                    else
                        s[stateIdx + ++d].m = p2Move(i, j, s[stateIdx + d].b);
                    continue;
                }
            } 
        }
        idx = atomicAdd(&globalIdx, 1);
    }
}

int16_t* scorePass(struct Board* boards, int numBoards, int depth, int p1Turn){
    int device;
    cudaGetDevice(&device);
    int smCount;
    cudaDeviceGetAttribute(&smCount, cudaDevAttrMultiProcessorCount, device);
    int activeBlocksPerSM;
    cudaOccupancyMaxActiveBlocksPerMultiprocessor(&activeBlocksPerSM, kernel, threadsPerBlock, dynamicSharedMemBytes);

    waveSize = activeBlocksPerSM * smCount;
    int bolcks = waveSize/BLOCK;
    int initalValue = waveSize*(BLOCK+1);
    struct Board* input;
    uint16_t* output;
    cudaMalloc((void**)&input, sizeof(struct Board)*numBoards);
    cudaMalloc((void**)&output, sizeof(uint16_t)*numBoards);
    cudaMemcpy(input, &boards, sizeof(struct Board)*numBoards, cudaMemcpyHostToDevice);
    cudaMemcpyToSymbol(globalCounter, &initialValue, sizeof(int));
    miniMaxKernal<<<blocks, BLOCK>>>(input, output, depth, p1Turn, numBoards);
    uint16_t* out = malloc(sizeof(uint16_t)*);
    return out
}