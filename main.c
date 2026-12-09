#include <stdio.h>
#include <string.h>

// ./sed_simplified input.txt -r "old" "new"
int main(int argc, char* argv[])
{
    if (argc < 4){
        fprintf(stderr, "Аргументов должно быть минимум 4\n");
        return 1;
    }

    char command;
    if (strcmp(argv[2], "-r") == 0) {
        command = 'r';
    } else if (strcmp(argv[2], "-d") == 0) {
        command = 'd';
    } else if (strcmp(argv[2], "-p") == 0) {
        command = 'p';
    } else if (strcmp(argv[2], "-s") == 0) {
        command = 's';    
    } else {
        fprintf(stderr, "Неверная команда\n");
        return 2;
    }
    
    if (argc != (command == 'r' ? 5 : 4)){
        fprintf(stderr, "Неверное кол-во аргументов\n");
        return 3;
    }



    return 0;
}
