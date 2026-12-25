%{
#include<stdio.h>
#include<string.h>
#include<stdlib.h>

int yylex(void);
int yyerror(const char *s);
extern int yylineno;
int errorFlag = 0;

typedef struct node{
        char *token;
        struct node *left;
        struct node *right;
        int line;
        long parIndex;
 }node;

node *mknode(char  *token, node *left, node *right);
void printtree(node *tree, int level);//level is for indentation
node* getTail(node *head);

#define YYSTYPE struct node*
node *root=NULL;
node *signedLiteral(char sign, node *value);
int validateProgram(node *tree);
void freeTree(node *tree);
%}
%token TRUE_LITERAL FALSE_LITERAL CHAR_LITERAL STRING_LITERAL INT_LITERAL REAL_LITERAL NULL_LITERAL
%token DEF LEFT_PARENTHESIS SEMI RIGHT_PARENTHESIS PAR COLON RETURNS VAR TYPE COMMA LEFT_SQUARE RIGHT_SQUARE FUNC_BEGIN FUNC_END PIPE 
%token BOOL CHAR INT REAL CHAR_PTR REAL_PTR INT_PTR 
%token STRING
%token IDENTIFIER
%token IF ELIF ELSE WHILE DO FOR CALL RETURN MAIN INVALID
%nonassoc IF_END
%nonassoc ELIF ELSE
%right EQUALS
%left OR
%left AND
%left EQ NEQ
%left LT GT LE GE
%left PLUS MINUS
%left STAR DIV
%right NOT AMPER DEREF UMINUS UPLUS 




%%
program: functions {if(!errorFlag){$$ = mknode("PROGRAM", $1, NULL); root=$$;}}
                  ;
functions:functions function {if(!errorFlag){getTail($1)->right = $2;$$=$1;}/**/}
                   | function{if(!errorFlag){$$=$1;}}
                   ;
function: DEF functionName LEFT_PARENTHESIS args RIGHT_PARENTHESIS COLON returns varsLists FUNC_BEGIN body FUNC_END{if(!errorFlag){$$ = mknode("FUNC",$2,NULL); $$->line=$2->line; $2->right= mknode("ARG",$4,NULL);getTail($2)->right= mknode("RETURNS",$7,NULL);getTail($2)->right= mknode("VAR",$8,NULL);getTail($2)->right= mknode("BODY",$10,NULL);}}
                   ;
functionName: IDENTIFIER {$$=$1;} | MAIN {$$=$1;} ;
returns:RETURNS type  {if(!errorFlag){$$=$2;} }
                | {if(!errorFlag){$$=mknode("VOID",NULL,NULL);} }
                ;
args:  {$$ = NULL;}
           | arg {if(!errorFlag){$$  = $1 ;}}
           | argss arg{if(!errorFlag){getTail($1)->right = $2;$$=$1;}}
           ;
argss: arg SEMI{if(!errorFlag){$$ = $1;}}
                | argss arg SEMI{if(!errorFlag){getTail($1)->right = $2;$$=$1;}}
                ;
arg: PAR type COLON IDENTIFIER {if(!errorFlag){$$=$2; $$->left=$4; $$->parIndex=($1->token[3]=='0') ? 0 : strtol($1->token+3,NULL,10); freeTree($1);  }}
        ;        

type: BOOL {if(!errorFlag){$$ = $1;}}| CHAR  {if(!errorFlag){$$ = $1;}}| INT {if(!errorFlag){$$ = $1;}} | REAL {if(!errorFlag){$$ = $1;}} | CHAR_PTR {if(!errorFlag){$$ = $1;}} | REAL_PTR {if(!errorFlag){$$ = $1;}} | INT_PTR {if(!errorFlag){$$ = $1;}}
         ;
varsLists:VAR varsLists1{if(!errorFlag){$$=$2;}}
                     | {if(!errorFlag){$$=NULL;}}
                     ;
varsLists1:  varsLists1 varsList{if(!errorFlag){getTail($1)->right = $2;$$=$1;}/**/}
                    | varsList{if(!errorFlag){$$=$1;}}
                    ;
varsList: TYPE type COLON list SEMI{if(!errorFlag){$$=$2; $$->left=$4;}}
                   | TYPE STRING COLON stringList SEMI {if(!errorFlag){$$=$2; $$->left=$4;}}
                  ;
list: item {if(!errorFlag){$$ = $1;}}
        | list1 item {if(!errorFlag){getTail($1)->right = $2;$$ = $1;}}
        ;
list1:item COMMA {if(!errorFlag){$$=$1;}}
          | list1 item COMMA {if(!errorFlag){getTail($1)->right = $2;$$=$1;}}
          ;
item:IDENTIFIER COLON declLiteral {if(!errorFlag){$$=$1; $$->left=$3; }}
           | IDENTIFIER {if(!errorFlag){$$=$1; }}
          ;
literal: TRUE_LITERAL {if(!errorFlag){$$ = $1;}}| FALSE_LITERAL  {if(!errorFlag){$$ = $1;}}| CHAR_LITERAL {if(!errorFlag){$$ = $1;}} | INT_LITERAL {if(!errorFlag){$$ = $1;}} | REAL_LITERAL {if(!errorFlag){$$ = $1;}} | NULL_LITERAL{if(!errorFlag){$$ = $1;}}
              ;
 
declLiteral: literal {if(!errorFlag){$$=$1;}}
           | MINUS INT_LITERAL {if(!errorFlag){$$=signedLiteral('-', $2);}}
           | PLUS INT_LITERAL {if(!errorFlag){$$=signedLiteral('+', $2);}}
           | MINUS REAL_LITERAL {if(!errorFlag){$$=signedLiteral('-', $2);}}
           | PLUS REAL_LITERAL {if(!errorFlag){$$=signedLiteral('+', $2);}}
           ;
stringList: stringItem {if(!errorFlag){$$ = $1;}}
        |stringList1 stringItem {if(!errorFlag){getTail($1)->right = $2;$$ = $1;}}
        ;
stringList1:stringItem COMMA {if(!errorFlag){$$=$1;}}
          | stringList1 stringItem COMMA {if(!errorFlag){getTail($1)->right = $2;$$=$1;}}
          ;
stringItem:IDENTIFIER  LEFT_SQUARE INT_LITERAL RIGHT_SQUARE COLON STRING_LITERAL {if(!errorFlag){$$=$1; $$->left=$3; $3->right = $6;}}
           | IDENTIFIER LEFT_SQUARE INT_LITERAL RIGHT_SQUARE{if(!errorFlag){$$=$1; $$->left=$3; }}
          ;
         

body:  {if(!errorFlag){$$=NULL;}}
      | functions {if(!errorFlag){$$=$1;}}
      | statements {if(!errorFlag){$$=$1;}}
      | functions statements {if(!errorFlag){getTail($1)->right=$2;$$=$1;}}
      ;

statements: statements statement {if(!errorFlag){getTail($1)->right=$2;$$=$1;}}
          | statement {if(!errorFlag){$$=$1;}}
          ;
statement: assignment {if(!errorFlag){$$=$1;}}
         | call SEMI {if(!errorFlag){$$=$1;}}
         | returnStatement {if(!errorFlag){$$=$1;}}
         | block {if(!errorFlag){$$=$1;}}
         | ifStatement {if(!errorFlag){$$=$1;}}
         | whileStatement {if(!errorFlag){$$=$1;}}
         | doWhileStatement {if(!errorFlag){$$=$1;}}
         | forStatement {if(!errorFlag){$$=$1;}}
         ;

assignment: assignmentCore SEMI {if(!errorFlag){$$=$1;}}
          ;
/* Also used inside the for header, without the semicolon. */
assignmentCore: lhs EQUALS expr {if(!errorFlag){$$=mknode("ASS",$1,NULL);$1->right=$3;}}
              ;
lhs: reference {if(!errorFlag){$$=$1;}}
   | STAR IDENTIFIER {if(!errorFlag){$$=mknode("DEREF",$2,NULL);}}
   ;
reference: IDENTIFIER {if(!errorFlag){$$=$1;}}
         | IDENTIFIER LEFT_SQUARE expr RIGHT_SQUARE {if(!errorFlag){$$=mknode("INDEX",$1,NULL);$1->right=$3;}}
         ;

expr: LEFT_PARENTHESIS expr RIGHT_PARENTHESIS {if(!errorFlag){$$=$2;}}
    | literal {if(!errorFlag){$$=$1;}}
    | STRING_LITERAL {if(!errorFlag){$$=$1;}}
    | reference {if(!errorFlag){$$=$1;}}
    | STAR IDENTIFIER %prec DEREF {if(!errorFlag){$$=mknode("DEREF",$2,NULL);}}
    | STAR LEFT_PARENTHESIS expr RIGHT_PARENTHESIS %prec DEREF {if(!errorFlag){$$=mknode("DEREF",$3,NULL);}}
    | AMPER reference %prec AMPER {if(!errorFlag){$$=mknode("REF",$2,NULL);}}
    | NOT expr {if(!errorFlag){$$=mknode("NOT",$2,NULL);}}
    | MINUS expr %prec UMINUS {if(!errorFlag){$$=mknode("MINUS",$2,NULL);}}
    | PLUS expr %prec UPLUS {if(!errorFlag){$$=mknode("PLUS",$2,NULL);}}
    | expr OR expr {if(!errorFlag){$$=mknode("OR",$1,NULL);$1->right=$3;}}
    | expr AND expr {if(!errorFlag){$$=mknode("AND",$1,NULL);$1->right=$3;}}
    | expr EQ expr {if(!errorFlag){$$=mknode("EQ",$1,NULL);$1->right=$3;}}
    | expr NEQ expr {if(!errorFlag){$$=mknode("NEQ",$1,NULL);$1->right=$3;}}
    | expr LT expr {if(!errorFlag){$$=mknode("LT",$1,NULL);$1->right=$3;}}
    | expr GT expr {if(!errorFlag){$$=mknode("GT",$1,NULL);$1->right=$3;}}
    | expr LE expr {if(!errorFlag){$$=mknode("LE",$1,NULL);$1->right=$3;}}
    | expr GE expr {if(!errorFlag){$$=mknode("GE",$1,NULL);$1->right=$3;}}
    | expr PLUS expr {if(!errorFlag){$$=mknode("PLUS",$1,NULL);$1->right=$3;}}
    | expr MINUS expr {if(!errorFlag){$$=mknode("MINUS",$1,NULL);$1->right=$3;}}
    | expr STAR expr {if(!errorFlag){$$=mknode("STAR",$1,NULL);$1->right=$3;}}
    | expr DIV expr {if(!errorFlag){$$=mknode("DIV",$1,NULL);$1->right=$3;}}
    | PIPE IDENTIFIER PIPE {if(!errorFlag){$$=mknode("LENGTH",$2,NULL);}}
    | call {if(!errorFlag){$$=$1;}}
    /* The language manual also gives foo() in an expression. */
    | IDENTIFIER LEFT_PARENTHESIS callArgs RIGHT_PARENTHESIS {if(!errorFlag){$$=mknode("CALL",$1,NULL);$1->right=mknode("ARG",$3,NULL);}}
    ;

call: CALL IDENTIFIER LEFT_PARENTHESIS callArgs RIGHT_PARENTHESIS {if(!errorFlag){$$=mknode("CALL",$2,NULL);$2->right=mknode("ARG",$4,NULL);}}
    ;
callArgs: {if(!errorFlag){$$=NULL;}}
        | callArgsList {if(!errorFlag){$$=$1;}}
        ;
callArgsList: expr {if(!errorFlag){$$=$1;}}
            | callArgsList COMMA expr {if(!errorFlag){getTail($1)->right=$3;$$=$1;}}
            ;
returnStatement: RETURN expr SEMI {if(!errorFlag){$$=mknode("RET",$2,NULL);$$->line=$2->line;}}
               ;
block: varsLists FUNC_BEGIN body FUNC_END {if(!errorFlag){$$=mknode("BLOCK",mknode("VAR",$1,NULL),NULL);$$->left->right=mknode("BODY",$3,NULL);}}
     ;
ifStatement: IF expr COLON statement ifTail {if(!errorFlag){$$=mknode("IF",$2,NULL);$2->right=$4;$4->right=$5;}}
           ;
ifTail: %prec IF_END {if(!errorFlag){$$=NULL;}}
      | ELSE COLON statement {if(!errorFlag){$$=mknode("ELSE",$3,NULL);}}
      | ELIF expr COLON statement ifTail {if(!errorFlag){$$=mknode("ELIF",$2,NULL);$2->right=$4;$$->right=$5;}}
      ;
whileStatement: WHILE expr COLON statement {if(!errorFlag){$$=mknode("WHILE",$2,NULL);$2->right=$4;}}
              ;
/* Both spellings after WHILE occur in the manual. */
doWhileStatement: DO COLON block WHILE optionalColon expr SEMI {if(!errorFlag){$$=mknode("DO-WHILE",$3,NULL);$3->right=$6;}}
                ;
optionalColon: {if(!errorFlag){$$=NULL;}}
             | COLON {if(!errorFlag){$$=NULL;}}
             ;
forStatement: FOR LEFT_PARENTHESIS assignmentCore SEMI expr SEMI assignmentCore RIGHT_PARENTHESIS COLON statement {if(!errorFlag){$$=mknode("FOR",$3,NULL);$3->right=$5;$5->right=$7;$7->right=$10;}}
            ;

%%
#include "lex.yy.c"

int main(){
    int result=yyparse();
    if(!result && !errorFlag && root && validateProgram(root))
        printtree(root,0);
    freeTree(root);
    return (result || errorFlag) ? 1 : 0;
}

int yyerror(const char *s){
    if(!errorFlag)
        fprintf(stderr,"SYNTAX_ERROR(line:%d): %s; near '%s'\n",yylineno,s,(yytext && *yytext) ? yytext : "EOF");
    errorFlag=1;
    return 0;
}

void printtree(node *tree, int level){
    if(!tree)
        return;
    for(int i=0;i<level;i++) printf("  ");
    printf("(%s",tree->token);
    if(tree->left){
        printf("\n");
        printtree(tree->left,level+1);
        for(int i=0;i<level;i++) printf("  ");
    }
    printf(")\n");
    if(tree->right)
        printtree(tree->right,level);
}

node *mknode(char *token,node *left,node *right){
    node *newnode=(node*)malloc(sizeof(struct node));
    char *newstr=(char*)malloc(strlen(token)+1);
    if(!newnode || !newstr){fprintf(stderr,"Out of memory\n");exit(1);}
    strcpy(newstr,token);
    newnode->left=left;
    newnode->right=right;
    newnode->token=newstr;
    newnode->line=yylineno;
    newnode->parIndex=0;
    return newnode;
}
node* getTail(node *head){
    if(!head) return NULL;
    node *current=head;
    while(current->right!=NULL) current=current->right;
    return current;
}
node *signedLiteral(char sign,node *value){
    char *str=(char*)malloc(strlen(value->token)+2);
    if(!str){fprintf(stderr,"Out of memory\n");exit(1);}
    str[0]=sign;
    strcpy(str+1,value->token);
    free(value->token);
    value->token=str;
    return value;
}
void freeTree(node *tree){
    if(!tree) return;
    freeTree(tree->left);
    freeTree(tree->right);
    free(tree->token);
    free(tree);
}

/* Structural checks only; no symbol table or type checking in this assignment. */
int isNode(node *tree,const char *name){return tree && strcmp(tree->token,name)==0;}
void structureError(node *tree,const char *s){
    fprintf(stderr,"SYNTAX_ERROR(line:%d): %s\n",tree ? tree->line : yylineno,s);
    errorFlag=1;
}
void validateFunction(node *tree,int topLevel);
void validateBody(node *tree,int returnsValue);
void validateStatement(node *tree,int returnsValue){
    node *child;
    if(!tree) return;
    if(isNode(tree,"RET")){
        if(!returnsValue) structureError(tree,"a procedure cannot return a value");
    }
    else if(isNode(tree,"BLOCK")){
        validateBody(tree->left->right->left,returnsValue);
    }
    else if(isNode(tree,"IF")){
        child=tree->left->right;
        validateStatement(child,returnsValue);
        for(child=child->right;child;child=child->right){
            if(isNode(child,"ELIF")) validateStatement(child->left->right,returnsValue);
            else if(isNode(child,"ELSE")) validateStatement(child->left,returnsValue);
        }
    }
    else if(isNode(tree,"WHILE")) validateStatement(tree->left->right,returnsValue);
    else if(isNode(tree,"DO-WHILE")) validateStatement(tree->left,returnsValue);
    else if(isNode(tree,"FOR")) validateStatement(tree->left->right->right->right,returnsValue);
}
void validateBody(node *tree,int returnsValue){
    for(node *current=tree;current;current=current->right){
        if(isNode(current,"FUNC")) validateFunction(current,0);
        else validateStatement(current,returnsValue);
    }
}
void validateFunction(node *tree,int topLevel){
    node *name=tree->left;
    node *args=name->right;
    node *returns=args->right;
    node *body=returns->right->right;
    int returnsValue=!isNode(returns->left,"VOID");
    long index=1;
    for(node *arg=args->left;arg;arg=arg->right,index++){
        if(arg->parIndex!=index)
            structureError(arg,"parameters must be numbered par1, par2, ... in order");
    }
    if(isNode(name,"_main_")){
        if(!topLevel || args->left || returnsValue)
            structureError(name,"_main_ must be a top-level procedure with no parameters");
    }
    if(returnsValue && !isNode(getTail(body->left),"RET"))
        structureError(name,"the last statement in a function must be return");
    validateBody(body->left,returnsValue);
}
int validateProgram(node *tree){
    int mainCount=0;
    for(node *current=tree->left;current;current=current->right){
        if(isNode(current->left,"_main_")) mainCount++;
        validateFunction(current,1);
    }
    return !errorFlag;
}
