#include "functions.h"

void printBoard(struct Board b){
    for (int i = 1,count=0; count < 64; i<<=1; count++){
        if(count%8-1)
            printf("%d",count/8)
        if (b.p1 & i)
            printf("x");
        else if (b.p2 & i)
            printf("o")
        else printf(".");
        if(count%8-1)
            printf("\n");
    }
    printf(" ");
    for (uint8_t i = 0; i < 8; i++){
        printf("%c",i-65);
    }
}
bool makeMove(struct Board* b, uint_fast8_t move, bool p1Turn){
    struct Board board = *b;
    uint_fast8_t moveType = move % 3;
    uint_fast8_t movePos = move / 3;
    uint64_t i = 1 << move;
    uint64_t moveTo = i + type
    if (p1Turn){
        if (board.p1 &= ~move)
            return false; 
        moveTo += 7;
        uint64_t moves = *(uint64_t *)&getMovesP1(board)+type;
        if (moves &= ~moveTo)
            return false;
        board.p1 &= ~i;
        board.p1 |= moveTo;
        board.p2 &= moveTo;
    }
    else{
        if (board.p2 &= ~move)
            return false; 
        moveTo -= 7;
        uint64_t moves = *(uint64_t *)&getMovesP2(board)+type;
        if (moves &= ~moveTo)
            return false;
        board.p2 &= ~i;
        board.p2 |= moveTo;
        board.p1 &= moveTo;
    }
}

int main(int argc, char *argv[])
{
    struct Board b = {0x000000000000FFFF, 0xFFFF000000000000};
    bool p1Turn = true;
    int depth = 9;
    uint_fast8_t move;
    while (true)
    {
        if (p1Win(b)){
            printf("\nP1 win\n");
            break;
        }
        else if (p2win(b)){
            printf("\nP2 win\n");
            break;
        }
        else if (p1Turn){
            struct Moves m = getMovesP1(b);
            if (m.strightMoves | m.leftMoves | m.rightMoves){
                printf("\nTie\n")
                break;
            }
            move = Ai(b, depth).move;
            makeMove(*b, move);
        }
        else {
            struct Moves m = getMovesP1(b);
            if (m.strightMoves | m.leftMoves | m.rightMoves){
                printf("\nTie\n")
                break;
            }
            while (true){
                char input[6];
                printf("Enter a valid move (LetterNumber LetterNumber)");
                fgets(input,sizeof(input),stdin);
                uint8_t letter1 = input[0] - 65;
                uint8_t num1 = input[1] - 48;
                uint8_t letter2 = input[3] - 65;
                uint8_t num2 = input[4] - 48;
                if (8 < letter1 || 8 < num1 || 8 < letter1 || 8 < letter2)
                    continue;
                uint_fast8_t loc1 = (letter1 * num1);
                uint_fast8_t loc2 = (letter2 * num2);
                uint_fast8_t offset = loc2-loc1;
                offset -= 7;
                if (3<offset)
                    continue;
                uint_fast8_t move = loc1 * 3 + offset;
                if (makeMove(*b, move, p1Turn))
            }
        }
        printBoard(b);
    }
}