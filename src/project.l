%option yylineno noyywrap nounput noinput
%x COMMENT
%%
"#->" {BEGIN(COMMENT);}
<COMMENT>"<-#" {BEGIN(INITIAL);}
<COMMENT>\n {;}
<COMMENT>. {;}
<COMMENT><<EOF>> {fprintf(stderr,"LEXICAL_ERROR(line:%d): unclosed comment\n",yylineno);errorFlag=1;return INVALID;}
"|" {return PIPE;}
"*" {return STAR;}
"/" {return DIV;}
"&" {return AMPER;}
"=" {return EQUALS;}
"or"|"||" {return OR;}
"and" {return AND;}
"not" {return NOT;}
"==" {return EQ;}
"!=" {return NEQ;}
"<" {return LT;}
">" {return GT;}
"<=" {return LE;}
">=" {return GE;}
"+"  {return PLUS;}
"-"  {return MINUS;}
"if" {return IF;}
"elif" {return ELIF;}
"else" {return ELSE;}
"while" {return WHILE;}
"do" {return DO;}
"for" {return FOR;}
"call" {return CALL;}
"return" {return RETURN;}
"_main_" {yylval = mknode(yytext,NULL,NULL);return IDENTIFIER;}
"begin" {return FUNC_BEGIN;}
"end" {return FUNC_END;}
"[" {return LEFT_SQUARE;}
"]" {return RIGHT_SQUARE;}
"," {return COMMA;}
";" {return SEMI;/*reserved words THAT ARE NOT TYPE*/}
"def" {return DEF;}
"(" {return LEFT_PARENTHESIS;}
")" {return RIGHT_PARENTHESIS;}
":" {return COLON;}
"returns" {return RETURNS;}
"var" {return VAR;}
"type" {return TYPE;}
"bool" {yylval = mknode(yytext, NULL, NULL);return BOOL;/*types*/}
"char" {yylval = mknode(yytext, NULL, NULL);return CHAR;}
"int" {yylval = mknode(yytext, NULL, NULL);return INT;}
"real" {yylval = mknode(yytext, NULL, NULL);return REAL;}
"char*" {yylval = mknode(yytext, NULL, NULL);return CHAR_PTR;}
"real*" {yylval = mknode(yytext, NULL, NULL);return REAL_PTR;}
"int*" {yylval = mknode(yytext, NULL, NULL);return INT_PTR;}
"string" {yylval = mknode(yytext, NULL, NULL);return STRING;}
"par"[0-9]+ {yylval = mknode(yytext,NULL,NULL);return PAR;}
"TRUE" {yylval = mknode(yytext, NULL, NULL);return TRUE_LITERAL;}
"FALSE" {yylval = mknode(yytext, NULL, NULL);return  FALSE_LITERAL;}
\'[\x20-\x7e]\' {yylval = mknode(yytext, NULL, NULL);return CHAR_LITERAL;}
\"[\x20-\x21\x23-\x7e]*\" {yylval = mknode(yytext, NULL, NULL);return STRING_LITERAL;}
0|[1-9][0-9]*|0[xX][0-9A-F]+ {yylval = mknode(yytext, NULL, NULL);return INT_LITERAL;}
([0-9]+\.[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?|[0-9]+[eE][+-]?[0-9]+ {yylval = mknode(yytext, NULL, NULL);return REAL_LITERAL;}
"null" {yylval = mknode(yytext, NULL, NULL);return NULL_LITERAL;}
[a-zA-Z][a-zA-Z0-9_]* {yylval = mknode(yytext, NULL, NULL);return IDENTIFIER;}
[ \t\r\n]+ {;}
0[0-9]+|0[xX][a-zA-Z0-9_]* {fprintf(stderr,"LEXICAL_ERROR(line:%d): invalid integer %s\n",yylineno,yytext);errorFlag=1;return INVALID;}
. {fprintf(stderr,"LEXICAL_ERROR(line:%d): illegal lexeme %s\n",yylineno,yytext);errorFlag=1;return INVALID;}
%%
