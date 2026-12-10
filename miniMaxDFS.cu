#include "bfs.h"
struct State{
    struct Board b;
    struct Moves m;
    int16_t alpha;
    int16_t beta;
    int16_t score;
};
__device__ int globalIdx = 0;
#define DEFULTSTATE (struct State){(struct Board){0,0},(struct Moves){UINT64_MAX,UINT64_MAX,UINT64_MAX},INT16_MIN,INT16_MAX,p1?INT16_MIN:INT16_MAX}
#define BACKPROP(score) {s[stateIdx + d] = DEFULTSTATE; d--;returnScore = (score); continue;}
#define UPDATESCORE(s, sn,a, b, p1) {\
    if(p1){\
        if((s)<(sn)){\
            (s) = (sn);\
                if ((a)<(s)){\
                    (a) = (s);\
                    if((b)<=(a)){\
                        BACKPROP((a))\
                    }\
                }\
            }\
        }\
        else{\
            if((sn)<(s)){\
                (s) = (sn);\
                if ((s)<(b)){\
                    (b) = (s);\
                        if((b)<=(a)){\
                            BACKPROP((b))\
                        }\
                    }\
                }\
            }\
        }
__global__ void miniMaxKernal(struct Board* in, int16_t* out, struct State* s, int depth, bool p1Turn, int n){
    INDEX
    int stateIdx = idx * (depth+1);
    while (true)
    {
        CHECKBOUNDS
        int d = 0;
        {
            bool p1 = p1Turn;
            for (int i = 0; i < depth; i++){
                s[stateIdx + i] = DEFULTSTATE; 
                p1 = !p1; 
            }
        }
        s[stateIdx].b = in[idx];
        int16_t returnScore; 
        while (0<=d){
            bool p1 = (!(d & 1)) ^ p1Turn;
            if (p1Win(s[stateIdx+d].b))
                BACKPROP(INT16_MAX)
            if (p2Win(s[stateIdx+d].b))
                BACKPROP(INT16_MIN)
            if (s[stateIdx + d].m.strightMoves == UINT64_MAX){
                struct Moves m;
                if(p1)
                    m = getMovesP1(s[stateIdx+d].b);
                else
                    m = getMovesP2(s[stateIdx+d].b);
                if(!(m.strightMoves | m.leftMoves | m.rightMoves))
                    BACKPROP(0)
                s[stateIdx+d].m = m;
            }
            else
                UPDATESCORE(s[stateIdx+d].score, returnScore, s[stateIdx+d].alpha,s[stateIdx+d].beta, p1)
            if (depth <= d){
                int16_t newScore = getScore(s[stateIdx + d].b);
                BACKPROP(newScore)
            }
            bool con = false;
            for (uint_fast8_t i = 0; i<3; i++){
                uint64_t *move = (uint64_t *)&s[stateIdx + d].m+i;
                if (*move){
                    long long j = 1ULL << CTZ(*move);
                    *move ^= j;
                    d++;
                    s[stateIdx + d].alpha = s[stateIdx + d-1].alpha;
                    s[stateIdx + d].beta = s[stateIdx + d-1].beta;
                    if (p1)
                        s[stateIdx + d].b = p1Move(i, j, s[stateIdx + d-1].b);
                    else
                        s[stateIdx + d].b = p2Move(i, j, s[stateIdx + d-1].b);
                    con = true;
                    break;
                }
            } 
            if (con)
                continue;
            BACKPROP(s[stateIdx + d].score)
        }
        out[idx] = returnScore;
        idx = atomicAdd(&globalIdx, 1);
    }
}

int16_t* scorePass(struct Board* boards, int numBoards, int depth, bool p1Turn){
    int device;
    cudaGetDevice(&device);
    int smCount;
    cudaDeviceGetAttribute(&smCount, cudaDevAttrMultiProcessorCount, device);
    int activeBlocksPerSM;
    cudaOccupancyMaxActiveBlocksPerMultiprocessor(&activeBlocksPerSM, miniMaxKernal, BLOCK, 0);

    int blocks = activeBlocksPerSM * smCount;
    int threads = blocks*BLOCK;
    struct Board* input;
    int16_t* output;
    struct State* buffer;
    cudaMalloc((void**)&input, sizeof(struct Board)*numBoards);
    cudaMalloc((void**)&output, sizeof(int16_t)*numBoards);
    cudaMalloc((void**)&buffer, sizeof(struct State)*threads*(depth+1));
    cudaMemcpy(input, boards, sizeof(struct Board)*numBoards, cudaMemcpyHostToDevice);
    cudaMemcpyToSymbol(globalIdx, &threads, sizeof(int));
    miniMaxKernal<<<blocks, BLOCK>>>(input, output, buffer, depth, p1Turn, numBoards);
    int16_t* out = (int16_t*)malloc(sizeof(int16_t)*numBoards);
    cudaDeviceSynchronize();
    cudaMemcpy(out, output, sizeof(int16_t)*numBoards, cudaMemcpyDeviceToHost);
    cudaFree(input);
    cudaFree(buffer);
    cudaFree(output);
    return out;
}