
/* definitions */

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tokendef.h"

 /* integers to track line and column numbers */
int scancol = 1;
int yycol = 1;
int scanlineno = 1;

 /* char pointer to pass error messages to driver.c */
char *yyerror;

 /* functions to update line and column numbers */
void updateCol();
void countLines();

 /* function to process a string literal */
int processString();

%}

%option yylineno
%option noyywrap

newline         \n
whitespace      [ \t]+
integer         [0-9]+
character       '([^'\\]|\\[nt'"\\])'
string          \"([^"\\\n]|\\.)*\"
untermstring    \"([^"\\\n]|\\.)*\n
identifier      [a-zA-Z][a-zA-Z0-9]*

comment_start   \/\*
comment_end     \*\/
comment_content [^*]|\*+[^*/]

%%

 /* rules */

 /* Keywords - must come before identifiers */
"if"            {yycol = scancol; scancol += yyleng; return KWD_IF;}
"else"          {yycol = scancol; scancol += yyleng; return KWD_ELSE;}
"while"         {yycol = scancol; scancol += yyleng; return KWD_WHILE;}
"int"           {yycol = scancol; scancol += yyleng; return KWD_INT;}
"string"        {yycol = scancol; scancol += yyleng; return KWD_STRING;}
"char"          {yycol = scancol; scancol += yyleng; return KWD_CHAR;}
"return"        {yycol = scancol; scancol += yyleng; return KWD_RETURN;}
"void"          {yycol = scancol; scancol += yyleng; return KWD_VOID;}

 /* Operators - multi-character operators first */
"<="            {yycol = scancol; scancol += yyleng; return OPER_LTE;}
">="            {yycol = scancol; scancol += yyleng; return OPER_GTE;}
"=="            {yycol = scancol; scancol += yyleng; return OPER_EQ;}
"!="            {yycol = scancol; scancol += yyleng; return OPER_NEQ;}
"++"            {yycol = scancol; scancol += yyleng; return OPER_INC;}
"--"            {yycol = scancol; scancol += yyleng; return OPER_DEC;}
"&&"            {yycol = scancol; scancol += yyleng; return OPER_AND;}
"||"            {yycol = scancol; scancol += yyleng; return OPER_OR;}
"<"             {yycol = scancol; scancol += yyleng; return OPER_LT;}
">"             {yycol = scancol; scancol += yyleng; return OPER_GT;}
"+"             {yycol = scancol; scancol += yyleng; return OPER_ADD;}
"-"             {yycol = scancol; scancol += yyleng; return OPER_SUB;}
"*"             {yycol = scancol; scancol += yyleng; return OPER_MUL;}
"/"             {yycol = scancol; scancol += yyleng; return OPER_DIV;}
"%"             {yycol = scancol; scancol += yyleng; return OPER_MOD;}
"="             {yycol = scancol; scancol += yyleng; return OPER_ASGN;}
"!"             {yycol = scancol; scancol += yyleng; return OPER_NOT;}

 /* Punctuation */
"["             {yycol = scancol; scancol += yyleng; return LSQ_BRKT;}
"]"             {yycol = scancol; scancol += yyleng; return RSQ_BRKT;}
"{"             {yycol = scancol; scancol += yyleng; return LCRLY_BRKT;}
"}"             {yycol = scancol; scancol += yyleng; return RCRLY_BRKT;}
"("             {yycol = scancol; scancol += yyleng; return LPAREN;}
")"             {yycol = scancol; scancol += yyleng; return RPAREN;}
","             {yycol = scancol; scancol += yyleng; return COMMA;}
";"             {yycol = scancol; scancol += yyleng; return SEMICLN;}
"@"             {yycol = scancol; scancol += yyleng; return OPER_AT;}

 /* Identifiers */
{identifier}    {yycol = scancol; scancol += yyleng; return ID;}

 /* Constants */
{integer}       {
    yycol = scancol;
    scancol += yyleng;
    /* Check for leading zeros */
    if (yytext[0] == '0' && yyleng > 1) {
        yyerror = "Illegal token";
        return ERROR;
    }
    return INTCONST;
}
{character}     {yycol = scancol; scancol += yyleng; return CHARCONST;}
{string}        {
    yycol = scancol;
    int result = processString();
    scancol += yyleng;  /* Always advance scancol past the string */
    return result;
}
{untermstring}  {yycol = scancol; scancol += yyleng; yyerror = "String spans multiple lines"; return ERROR;}

 /* Comments */
{comment_start}{comment_content}*{comment_end}  {countLines();}
{comment_start}{comment_content}*\n             {yycol = scancol; countLines(); yyerror = "Unterminated comment"; return ERROR;}

 /* Other */
{newline}       {scancol = 1; scanlineno++; yylineno = scanlineno;}
{whitespace}    {scancol += yyleng;}
.               {yycol = scancol; scancol += yyleng; yyerror = "Illegal token"; return ERROR;}

%%

/* user routines */

/* 
Implement this function to keep track of column numbers
*/
void updateCol(){
    scancol += yyleng;
}

/* 
Implement this function to keep track of line numbers
*/
void countLines(){
    int i;
    for (i = 0; i < yyleng; i++) {
        if (yytext[i] == '\n') {
            scanlineno++;
            yylineno = scanlineno;
            scancol = 1;
        } else {
            scancol++;
        }
    }
}

/* 
Implement this function to
check for illegal escape sequences in string literals
and
convert valid escape sequences into escaped characters
(string[0] == '\\' and string[1] == 'n', then string[0] should be '\n')
*/
int processString(){
    int i, j;
    int len = yyleng;
    char *str = yytext;
    int start_col = scancol;  /* Save starting column for error reporting */
    
    /* Process the string in-place, skipping opening and closing quotes */
    j = 0;
    
    for (i = 1; i < len - 1; i++) {  /* Skip opening and closing quotes */
        if (str[i] == '\\') {
            /* Handle escape sequences */
            int backslash_col = start_col + i - 1;  /* Column of the backslash */
            i++;  /* Move past the backslash */
            if (i >= len - 1) {
                /* Backslash at end of string */
                yycol = backslash_col;
                yyerror = "Unrecognized escape character in String";
                return ERROR;
            }
            
            switch (str[i]) {
                case 'n':
                    str[j] = '\n';
                    j++;
                    break;
                case 't':
                    str[j] = '\t';
                    j++;
                    break;
                case '"':
                    str[j] = '"';
                    j++;
                    break;
                case '\\':
                    str[j] = '\\';
                    j++;
                    break;
                default:
                    /* Unrecognized escape sequence - report at the character after backslash */
                    yycol = backslash_col + 1;
                    yyerror = "Unrecognized escape character in String";
                    return ERROR;
            }
        } else {
            str[j] = str[i];
            j++;
        }
    }
    str[j] = '\0';
    
    return STRCONST;
}
