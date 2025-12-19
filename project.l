%{
#include <stdlib.h>
#include <string.h>
#include "project.tab.h"
%}

%%

"closet"        { return CLOSET; }
"box"           { return BOX; }
"at"            { return AT; }
"size"          { return SIZE; }
"end"           { return END; }

[0-9]+          { yylval.intval = atoi(yytext); return INT; }

[a-zA-Z][a-zA-Z0-9_]* {
                        yylval.strval = strdup(yytext);
                        return ID;
                      }

[ \t\r\n]+        { /* ignore */ }

.               { printf("Lexical error: %s\n", yytext); }

%%

int yywrap() {
    return 1;
}
