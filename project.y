%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_BOXES 200
#define MAX_ERRORS 200

int yylex();
int yyerror(const char *m);
extern FILE* yyin;

int width, height;

typedef struct {
    char id[50];
    int x, y, w, h;
} Box;

Box boxes[MAX_BOXES];
int boxCount = 0;

// Error buffer
char* errors[MAX_ERRORS];
int errorCount = 0;

// Error counters by type
int boundaryErrors = 0;
int overlapErrors = 0;
int duplicateErrors = 0;

void addError(const char* msg) {
    if (errorCount < MAX_ERRORS) {
        errors[errorCount++] = strdup(msg);
    }
}

// Check if box is within closet boundaries
int checkBoundary(char* id, int x, int y, int w, int h) {
    if (x < 0 || y < 0 || x + w > width || y + h > height) {
        char msg[200];
        sprintf(msg, "[BOUNDARY] Box '%s' exceeds closet limits (box: x=%d,y=%d,w=%d,h=%d | closet: %dx%d)", 
                id, x, y, w, h, width, height);
        addError(msg);
        boundaryErrors++;
        return 0;
    }
    return 1;
}

// Check if two boxes overlap
int boxesOverlap(Box* a, Box* b) {
    return !(a->x + a->w <= b->x || b->x + b->w <= a->x ||
             a->y + a->h <= b->y || b->y + b->h <= a->y);
}

// Check for overlaps with existing boxes
int checkOverlap(char* id, int x, int y, int w, int h) {
    Box newBox = { .x = x, .y = y, .w = w, .h = h };
    for (int i = 0; i < boxCount; i++) {
        if (boxesOverlap(&newBox, &boxes[i])) {
            char msg[200];
            sprintf(msg, "[OVERLAP] Box '%s' overlaps with box '%s'", id, boxes[i].id);
            addError(msg);
            overlapErrors++;
            return 0;
        }
    }
    return 1;
}

// Check if identifier is unique
int checkUniqueId(char* id) {
    for (int i = 0; i < boxCount; i++) {
        if (strcmp(boxes[i].id, id) == 0) {
            char msg[200];
            sprintf(msg, "[DUPLICATE] Box identifier '%s' already exists", id);
            addError(msg);
            duplicateErrors++;
            return 0;
        }
    }
    return 1;
}

void addBox(char* id, int x, int y, int w, int h) {
    checkUniqueId(id);
    checkBoundary(id, x, y, w, h);
    checkOverlap(id, x, y, w, h);
    
    if (boxCount < MAX_BOXES) {
        strcpy(boxes[boxCount].id, id);
        boxes[boxCount].x = x;
        boxes[boxCount].y = y;
        boxes[boxCount].w = w;
        boxes[boxCount].h = h;
        boxCount++;
    }
    free(id);
}

void printBoxes() {
    printf("\n");
    printf("╔══════════════════════════════════════════════════════════════╗\n");
    printf("║              CLOSET CONFIGURATION REPORT                     ║\n");
    printf("╚══════════════════════════════════════════════════════════════╝\n\n");

    // Section 1: Closet Dimensions
    printf("┌─────────────────────────────────────────────────────────────┐\n");
    printf("│ 1. CLOSET DIMENSIONS                                        │\n");
    printf("├─────────────────────────────────────────────────────────────┤\n");
    printf("│   Width:  %-10d                                        │\n", width);
    printf("│   Height: %-10d                                        │\n", height);
    printf("│   Area:   %-10d square units                           │\n", width * height);
    printf("└─────────────────────────────────────────────────────────────┘\n\n");

    // Section 2: Parsed Layout
    printf("┌─────────────────────────────────────────────────────────────┐\n");
    printf("│ 2. PARSED LAYOUT (%d boxes)                                  \n", boxCount);
    printf("├─────────────────────────────────────────────────────────────┤\n");
    if (boxCount == 0) {
        printf("│   No boxes defined.                                         │\n");
    } else {
        for (int i = 0; i < boxCount; i++) {
            printf("│   [%2d] %-12s at (%3d,%3d) size %3dx%-3d               \n",
                   i + 1, boxes[i].id,
                   boxes[i].x, boxes[i].y,
                   boxes[i].w, boxes[i].h);
        }
    }
    printf("└─────────────────────────────────────────────────────────────┘\n\n");

    // Section 3: Constraint Verification
    printf("┌─────────────────────────────────────────────────────────────┐\n");
    printf("│ 3. CONSTRAINT VERIFICATION                                  │\n");
    printf("├─────────────────────────────────────────────────────────────┤\n");
    printf("│   Boundary Check:     %s (%d violation%s)              \n", 
           boundaryErrors == 0 ? "PASSED ✓" : "FAILED ✗", 
           boundaryErrors, boundaryErrors == 1 ? "" : "s");
    printf("│   Overlap Check:      %s (%d violation%s)              \n", 
           overlapErrors == 0 ? "PASSED ✓" : "FAILED ✗", 
           overlapErrors, overlapErrors == 1 ? "" : "s");
    printf("│   Unique ID Check:    %s (%d violation%s)              \n", 
           duplicateErrors == 0 ? "PASSED ✓" : "FAILED ✗", 
           duplicateErrors, duplicateErrors == 1 ? "" : "s");
    printf("└─────────────────────────────────────────────────────────────┘\n\n");

    // Section 4: Errors (if any)
    if (errorCount > 0) {
        printf("┌─────────────────────────────────────────────────────────────┐\n");
        printf("│ 4. ERROR DETAILS                                            │\n");
        printf("├─────────────────────────────────────────────────────────────┤\n");
        for (int i = 0; i < errorCount; i++) {
            printf("│   %s\n", errors[i]);
            free(errors[i]);
        }
        printf("└─────────────────────────────────────────────────────────────┘\n\n");
    }

    // Section 5: Summary
    printf("╔══════════════════════════════════════════════════════════════╗\n");
    if (errorCount == 0) {
        printf("║  STATUS: SUCCESS - All constraints satisfied                 ║\n");
    } else {
        printf("║  STATUS: FAILED - %d error(s) detected                        \n", errorCount);
    }
    printf("╚══════════════════════════════════════════════════════════════╝\n");
}
%}

%union {
    int intval;
    char* strval;
}

%token CLOSET BOX AT SIZE END
%token <intval> INT
%token <strval> ID

%start program
%%

program
    : closet boxes END   { printBoxes(); }
    ;

closet
    : CLOSET INT INT     { width = $2; height = $3; }
    ;

boxes
    : boxes box
    | /* empty */
    ;

box
    : BOX ID AT INT INT SIZE INT INT
      { addBox($2, $4, $5, $7, $8); }
    ;

%%

int yyerror(const char *m) {
    printf("Syntax error: %s\n", m);
    return 0;
}

int main(int argc, char* argv[]) {
    if (argc != 2) {
        printf("Usage: %s <filename>\n", argv[0]);
        return 1;
    }
    
    FILE* file = fopen(argv[1], "r");
    if (!file) {
        printf("Error: Cannot open file '%s'\n", argv[1]);
        return 1;
    }
    
    yyin = file;
    yyparse();
    fclose(file);
    
    return 0;
}
