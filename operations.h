#ifndef OPERATIONS_H
#define OPERATIONS_H    

#include <stdio.h>

void process_line(FILE *output, 
                  const char* line, 
                  int has_newline, 
                  char command, 
                  const char* text, 
                  const char* replacement
                );

#endif
