#include "bfs.h"
struct State{
    struct Board b;
    struct Moves m;
    int16_t alpha;
    int16_t beta;
    int16_t score;
};
#define CUDA_CHECK(x) if (x != cudaSuccess) {exit(1);}

__device__ int globalIdx = 0;
#define DEFULTSTATE(board,a,b,p1) (struct State){board,(struct Moves){UINT64_MAX,UINT64_MAX,UINT64_MAX},a,b,p1?INT16_MIN:INT16_MAX}
#define BACKPROP(score) {returnScore = (score);d--; continue;}
#define UPDATESCORE(s, sn,a, b, p1) {\
    if(p1){\
        if((s)<(sn)){\
            (s) = (sn);\
                if ((a)<(s)){\
                    (a) = (s);\
                    if((b)<=(a)){\
                        BACKPROP((s))\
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
                            BACKPROP((s))\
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
        bool p1 = p1Turn;
        s[stateIdx] = DEFULTSTATE(in[idx],INT16_MIN,INT16_MAX,p1Turn);
        int16_t returnScore; 
        int d = 0;
        while (0<=d){
            p1 = (!(d & 1))? p1Turn : !p1Turn;
            if (p1Win(s[stateIdx+d].b))
                BACKPROP(INT16_MAX)
            if (p2Win(s[stateIdx+d].b))
                BACKPROP(INT16_MIN)
            if (depth <= d){
                int16_t newScore = getScore(s[stateIdx + d].b);
                BACKPROP(newScore)
            }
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
            bool con = false;
            for (uint_fast8_t i = 0; i<3; i++){
                uint64_t *move = (uint64_t *)&s[stateIdx + d].m+i;
                if (*move){
                    long long j = 1ULL << CTZ(*move);
                    *move ^= j;
                    struct Board newBoard;
                    if (p1)
                        newBoard = p1Move(i, j, s[stateIdx + d].b);
                    else
                        newBoard = p2Move(i, j, s[stateIdx + d].b);
                    s[stateIdx + d+1] = DEFULTSTATE(newBoard,s[stateIdx + d].alpha,s[stateIdx + d].beta, !p1);
                    d++;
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
    CUDA_CHECK(cudaMalloc((void**)&input, sizeof(struct Board)*numBoards));
    CUDA_CHECK(cudaMalloc((void**)&output, sizeof(int16_t)*numBoards));
    CUDA_CHECK(cudaMalloc((void**)&buffer, sizeof(struct State)*threads*(depth+1)));
    #ifndef GPUBFS
        CUDA_CHECK(cudaMemcpy(input, boards, sizeof(struct Board)*numBoards, cudaMemcpyHostToDevice));
    #else
        input = boards;
    #endif
    CUDA_CHECK(cudaMemcpyToSymbol(globalIdx, &threads, sizeof(int)));
    miniMaxKernal<<<blocks, BLOCK>>>(input, output, buffer, depth, p1Turn, numBoards);
    int16_t* out;
    #ifndef GPUBFS
        out = (int16_t*)malloc(sizeof(int16_t)*numBoards);
        CUDA_CHECK(cudaDeviceSynchronize());
        CUDA_CHECK(cudaMemcpy(out, output, sizeof(int16_t)*numBoards, cudaMemcpyDeviceToHost));
        CUDA_CHECK(cudaFree(output));
    #else
        out = output;
        CUDA_CHECK(cudaDeviceSynchronize());
    #endif
    CUDA_CHECK(cudaFree(input));
    CUDA_CHECK(cudaFree(buffer));
    
    return out;
}