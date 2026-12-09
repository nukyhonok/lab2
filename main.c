#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include "operations.h"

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

    // ==========================================

    const char* path = argv[1];
    const char* text = argv[3];
    const char* replacement = command == 'r' ? argv[4] : "";

    FILE* input = fopen(path, "r+");
    if (input == NULL) {
        perror("Не получилось открыть файл");
        return 4;
    }

    FILE* output = fopen("temp.txt", "w");
    if (output == NULL) {
        perror("Не получилось открыть файл");
        fclose(input);
        return 5;
    }

    char* line = NULL;
    int len;
    size_t capacity = 0;
    int status = 0;

    while((len = getline(&line, &capacity, input)) != -1)
    {
        int has_newline = line[len-1] == '\n';
        
        if (has_newline)
            line[len-1] = '\0';

        process_line(output, line, has_newline, command, text, replacement);

        if (ferror(output)) {
            perror("Ошибка записи");
            status = 1;
            break;
        }
    }

    if (ferror(output) || (!status && !feof(input)))
    {
        perror("Ошибка чтения");
        status = 1;
    }

    free(line);
    fclose(input);

    if (fclose(output) == EOF) 
    {
        perror("Ошибка записи");
        status = 1;
    }

    if (status == 0) 
    {
        if (rename("temp.txt", path) != 0)
        {
            perror("Ошибка перезаписи");
            status = 1;
        }
    }

    if (status == 1)
    {
        remove("temp.txt");
    }

    // ==========================================

    return status;
}
