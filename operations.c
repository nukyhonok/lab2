#include "operations.h"
#include <string.h>


void replace_text(FILE *output, 
                  const char* line, 
                  const char* text, 
                  const char* replacement
                 )
{
    const char* found;

    while((found = strstr(line, text)) != 0)
    {
        fwrite(line, 1, found - line, output);

        fputs(replacement, output);

        line = found + strlen(text);
    }

    fputs(line, output);
}


void process_line(FILE *output, 
                  const char* line, 
                  int has_newline, 
                  char command, 
                  const char* text, 
                  const char* replacement
                )
{
    switch (command)
    {
    case 'r':
        replace_text(output, line, text, replacement);
    break;

    case 'd':
        if (strstr(line, text) != 0) {
            return;
        }
        fputs(line, output);
    break;

    case 'p':
        fputs(text, output);
        fputs(line, output);
    break;

    case 's':
        fputs(line, output);
        fputs(text, output);
    break;
    }

    if (has_newline)
    {
        fputc('\n', output);
    }
}