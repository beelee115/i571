#!/usr/bin/env -S prolog
%-*- mode: prolog -*-

:- module(prj2_lang, [ parse_str/2, parse/2, tokenize/2, eval/2, process/2 ]).


/* Original Project 2 grammar:
# Simple expression language for a *single* expression.
expr
  : lambda_expr
  | if_expr
  | let_expr
  | logical_expr
  ;
lambda_expr
  : 'lambda' '(' ( ID ( ',' ID )* )?  ')' expr
  ;
if_expr
  : 'if' expr 'then' expr 'else' expr
  ;
let_expr
  : ( 'let' | 'let*' | 'letrec' ) def+ 'in' expr
  ;
def
  : ID '=' expr
  ;
logical_expr
  : not_expr ( ( '&&' | '||' ) not_expr )*
  ;
not_expr
  : '!' not_expr
  | rel_expr
  ;
rel_expr
  : arith_expr ( ( '<' | '<=' | '>' | '>=' | '==' | '!=' ) arith_expr )?
  ;
arith_expr
  : arith_term ( ( '+' | '-' ) arith_term )*
  ;
arith_term
  : arith_factor ( ( '*' | '/' | '%' ) arith_term )*
  ;
arith_factor
  : '-' arith_factor
  | ID ( '(' ( expr ( ',' expr )* )? ')' )?  # identifier or function application 
  | INT
  | '(' expr ')'
  ;
  
# Lexical considerations:
# Comments: # to end-of-line
# Non-trivial tokens (kind != lexeme) are ID and INT.
# Trivial multi-char tokens are 'lambda', 'if', 'then', 'else',
# 'let', 'let*', 'letrec', '&&', '||', '<=', '>=', '==', '!='.
# All other tokens are trivial single char tokens

  
# Lexical considerations:
# Comments: # to end-of-line
# Non-trivial tokens (kind != lexeme) are ID and INT.
# Trivial multi-char tokens are 'lambda', 'if', 'in', 'then', 'else',
# 'let', 'let*', 'letrec', '&&', '||', '<=', '>=', '==', '!='.
# All other tokens are trivial single char tokens

*/

/*
The AST to be produced has these alternatives:

AST
  : lambda(ParamsList, Body)      #ParamsList: list of atom
  | if(Cond, Then, Else)
  | let(LetKind, DefsList, Expr)  #LetKind: parallel | sequential | recursive
                                  #DefsList: list of def/2 below
  | def(Id, Expr)                 #Id: atom
  | app(Name, ArgsList)           #Name: atom; ArgsList: list of AST
  | op2(Op, Rand1, Rand2)         #Op: atom; one of '+', '-', '*', '/', '%',
                                  #'<', '=='.
  | id(Id)                        #Id: atom
  | int(Value)                    #Value: integer
  ;

Types of all subfields without types specified in the comments should be ASTs.

*/

/* Transform above grammar to be suitable for a DCG:

expr
  : lambda_expr
  | if_expr
  | let_expr
  | logical_expr
  ;
lambda_expr
  : 'lambda' '(' id_list ')' expr
  ;

#replace optional list with empty alternative
id_list
  : ID id_list1
  | #empty
  ;

# replace repeated comman with right recursion and empty alternative
id_list1
  : ',' ID id_list1
  | #empty
  ;

if_expr
  : 'if' expr 'then' expr 'else' expr
  ;
let_expr
  : let_kind def def_list 'in' expr
  ;

let_kind
  : 'let'
  | 'let*'
  | 'letrec'
  ;

#zero or more additional def, right recursion
def_list
  : def def_list
  | #empty
  ;

def
  : ID '=' expr
  ;
# recursive non-terminal
logical_expr
  : not_expr logical_expr_rest
  ;

# replace repetition with right recursion
logical_expr_rest
  : '&&' not_expr logical_expr_rest
  | '||' not_expr logical_expr_rest
  | #empty
  ;

# no transformation needed already right recursive
not_expr
  : '!' not_expr
  | rel_expr
  ;

# replace (?) with non-terminal containing empty
rel_expr
  : arith_expr rel_expr_rest
  ;
rel_expr_rest
  : '<' arith_expr
  | '<=' arith_expr
  | '>' arith_expr
  | '>=' arith_expr
  | '==' arith_expr
  | '!=' arith_expr
  | #empty
  ;

arith_expr
  : arith_term arith_expr_rest
  ;

arith_expr_rest
  : '+' arith_term arith_expr_rest
  | '-' arith_term arith_expr_rest
  | #empty
  ;

arith_term
  : arith_factor arith_term_rest
  ;

arith_term_rest
  : '*' arith_term arith_term_rest
  | '/' arith_term arith_term_rest
  | '%' arith_term arith_term_rest
  | #empty
  ;

# replace with separate alternatives for id and func application
arith_factor
  : '-' arith_factor
  | ID '(' expr_list ')'
  | INT
  | '(' expr ')'
  ;

# same structure as id_list
expr_list
  : expr expr_list1
  | #empty
  ;

# replace repeated comma with right recursion
expr_list1
  : ',' expr expr_list1
  | #empty
  ;

*/

/***************************** Parser **********************************/

% Ast is an AST parsed from Prolog string Str.
parse_str(Str, Ast) :-
    tokenize(Str, Tokens),
    parse(Tokens, Ast).

% AST is an AST parsed from token list Tokens.  Each token is represented
% as a Prolog term tok(Kind, Lexeme).
%
% parse/2 can fail on syntax error.
parse(Tokens, Ast) :-
    expr(Ast, Tokens, []).

%% #8
%% "30-points"

%% Start DCG Rules.  

expr(E) --> lambda_expr(E).
expr(E) --> if_expr(E).
expr(E) --> let_expr(E).
expr(E) --> logical_expr(E).

/***************************** Let expr **********************************/
let_expr(let(LetKind, [Def|Defs], E)) -->
    let_kind(LetKind),
    def(Def),
    def_list(Defs),
    [tok(in, _)],
    expr(E).
    
let_kind(parallel) -->
    [tok(let, _)].

let_kind(sequential) -->
    [tok('let*', _)].

let_kind(recursive) -->
    [tok(letrec, _)].

%recursively construct list of definitions, each parsed definition is added to head of list
def_list([Def|Defs]) -->
    def(Def),
    def_list(Defs).
% no more additional definitions
def_list([]) --> [].

% definition consists of identifier, equal sign, and expression
def(def(Id, E)) -->
    [tok(id, IdStr), tok('=', _)],
    { atom_string(Id, IdStr)},
    expr(E).
lambda_expr(lambda(Ids, E)) -->
    [ tok(lambda, _), tok('(', _) ], id_list(Ids), [ tok(')', _) ], expr(E).

id_list([Id|Ids])  -->
    [ tok(id, IdStr) ], { atom_string(Id, IdStr) }, id_list1(Ids).
id_list([]) --> [].
id_list1([Id|Ids]) -->
    [ tok(',', _), tok(id, IdStr) ],
    { atom_string(Id, IdStr) },
    id_list1(Ids).
id_list1([]) --> [].

if_expr(if(Cond, Then, Else)) -->
    [ tok(if, _) ],  expr(Cond),
    [ tok(then, _) ], expr(Then),
    [ tok(else, _) ], expr(Else).

/**************************** Arithmetic ********************************/
% unary minus
arith_factor(op2('-', int(0), F)) -->
    [tok('-', _)],
    arith_factor(F).

% identifier followed by parenthesis is a function application
arith_factor(app(Name,Args)) -->
    [tok(id, NameStr), tok('(', _)],
    {atom_string(Name, NameStr)},
    expr_list(Args),
    [tok(')', _)].

% identifier without parentheses becomes an id AST
arith_factor(id(Id)) -->
    [tok(id, IdStr)],
    {atom_string(Id, IdStr)}.

% convert integer lexeme from a string into a number
arith_factor(int(Value)) -->
    [tok(int, IntStr)],
    {number_string(Value, IntStr)}.

%parentheses group expression, here return ast of inner expression
arith_factor(E) -->
    [tok('(', _)],
    expr(E),
    [tok(')', _)].

/**************************** Expression List ********************************/
% parse first argument as an expressoin using recursion to parse comma separated arguments
expr_list([E|Es]) -->
    expr(E),
    expr_list1(Es).

% function application can have zero arguments
expr_list([]) --> [].

% match comma followed by another expression
expr_list1([E|Es]) -->
    [tok(',', _)],
    expr(E),
    expr_list1(Es).

% no arguments remain
expr_list1([]) --> [].

/**************************** Arithmetic term ********************************/
% parse first arithmetic factor
arith_term(T) -->
    arith_factor(F),
    arith_term_rest(F, T).

% match multiplication and parse next factor
% recursively process remaining operators
arith_term_rest(F, T) -->
    [tok('*', _)],
    arith_factor(F1),
    arith_term_rest(op2('*', F, F1), T).

% handle division using same technique
arith_term_rest(F, T) -->
    [tok('/', _)],
    arith_factor(F1),
    arith_term_rest(op2('/', F, F1), T).

% handle the modulo
arith_term_rest(F, T) -->
    [tok('%', _)],
    arith_factor(F1),
    arith_term_rest(op2('%', F, F1), T).

% no more operators so ast is final result
arith_term_rest(F, F) --> [].

/**************************** Arithmetic expression ********************************/
%parse first arithmetic term
arith_expr(E) -->
    arith_term(T),
    arith_expr_rest(T,E).

% match addition and parse next term - similar to before
arith_expr_rest(T, E) -->
    [tok('+', _)],
    arith_term(T1),
    arith_expr_rest(op2('+',T, T1), E).

% match subtraction and parse next term
arith_expr_rest(T, E) -->
    [tok('-', _)],
    arith_term(T1),
    arith_expr_rest(op2('-',T, T1), E).

% no other operators just return ast
arith_expr_rest(T, T) --> [].

/**************************** relation expr ********************************/
% parse left arith expr
rel_expr(E) -->
  arith_expr(A),
  rel_expr_rest(A, E).

% less than supported by Evaluator
rel_expr_rest(A, op2('<', A, B)) -->
  [tok('<', _)],
  arith_expr(B).

% greater than is equivalent to less than but reversed b and A
rel_expr_rest(A, op2('<', B, A)) -->
  [tok('>', _)],
  arith_expr(B).

% A <= B is A < B or A == B
rel_expr_rest(A, if(op2('<', A, B), int(1), if(op2('==', A, B), int(1), int(0)))) -->
  [tok('<=', _)],
  arith_expr(B).

% A >= B is B < A or A == B
rel_expr_rest(A, if(op2('<', B, A), int(1), if(op2('==', B, A), int(1), int(0)))) -->
  [tok('>=', _)],
  arith_expr(B).

% equality is supported
rel_expr_rest(A, op2('==', A, B)) -->
  [tok('==', _)],
  arith_expr(B).

% inequality is negation of equality
rel_expr_rest(A, if(op2('==', A, B), int(0), int(1))) -->
  [tok('!=', _)],
  arith_expr(B).

%no relational op just return the AST
rel_expr_rest(A, A) --> [].

/**************************** not expr ********************************/
% if operand is non zero return 0 else return 1
not_expr(if(E, int(0), int(1))) -->
  [tok('!', _)],
  not_expr(E).

% no logical not operator is present
not_expr(E) -->
  rel_expr(E).

/**************************** logical expr ********************************/
% parse first not expression
logical_expr(E) -->
  not_expr(N),
  logical_expr_rest(N, E).

% normalize logical and using nested if
% n is false return 0 without evaluating N1
logical_expr_rest(N, E) -->
  [tok('&&', _)],
  not_expr(N1),
  logical_expr_rest(if(N, if(N1, int(1), int(0)), int(0)), E).

% normalize logical or like we did with the and
logical_expr_rest(N, E) -->
  [tok('||', _)],
  not_expr(N1),
  logical_expr_rest(if(N, int(1), if(N1, int(1), int(0))), E).

  % no additional operators just return AST
  logical_expr_rest(N, N) --> [].

/**************************** Evaluator ********************************/

eval(Ast, Val) :-
    eval(Ast, [], Val).

eval(lambda(ParamsList, Body), Env, closure(ParamsList, Body, Env)).
eval(if(Cond, Then, Else), Env, Val) :-
    eval(Cond, Env, Cond1),
    (Cond1 \= 0 ->
	 eval(Then, Env, Val)
    ;   eval(Else, Env, Val)
    ).
eval(op2(Op, Rand1, Rand2), Env, Val) :-
    eval(Rand1, Env, Val1),
    eval(Rand2, Env, Val2),
    do_op(Op, Val1, Val2, Val).
eval(app(Name, ArgsList), Env0, Val) :-
    member((Name, NameValue), Env0) ->
	NameValue = closure(Params, Body, Env1) ->
	    (length(ArgsList, N), length(Params, N)) ->
		eval_app(Params, ArgsList, Env0, Env1, Body, Val)
            ; error('# of actuals does not match # of formals')
        ; error(format("%s does not refer to a function", [Name]))
    ; error(format('unknown function %s', [Name])).
eval(id(Id), Env, Val) :-
    member((Id, Val1), Env) ->
	Val = Val1
    ;   error(format('unknown identifier ~s', Id)).
eval(int(Value), _Env, Value).
eval(let(parallel, DefsList, Expr), Env, Val) :-
    eval_parallel_let(DefsList, Expr, Env, Val).
eval(let(sequential, DefsList, Expr), Env, Val) :-
    eval_sequential_let(DefsList, Expr, Env, Val).
eval(let(recursive, DefsList, Expr), Env, Val) :-
    eval_recursive_let(DefsList, Expr, Env, Val).

/************************** Evaluator Helpers **************************/

eval_app([], [], Env0, Env1, Body, Val) :-
    append(Env1, Env0, BodyEnv),
    eval(Body, BodyEnv, Val).
eval_app([Param|Params], [Arg|Args], Env0, Env, Body, Val) :-
    eval(Arg, Env0, V),
    eval_app(Params, Args, Env0, [(Param, V)|Env], Body, Val).	 

eval_parallel_let(DefsList, Expr, Env, Val) :-
    eval_parallel_defs(DefsList, Env, Env1),
    eval(Expr, Env1, Val).
eval_parallel_defs([], Env0, Env0).
eval_parallel_defs([def(Id, Expr)|Defs], Env0, [(Id, V)|Env1]) :-
    eval(Expr, Env0, V),
    eval_parallel_defs(Defs, Env0,  Env1).

eval_sequential_let(DefsList, Expr, Env, Val) :-
    eval_sequential_defs(DefsList, Env, Env1),
    eval(Expr, Env1, Val).
eval_sequential_defs([], Env, Env).
eval_sequential_defs([def(Id, Expr)|Defs], Env, Env1) :-
    eval(Expr, Env, V),
    eval_sequential_defs(Defs, [(Id, V)|Env], Env1).

eval_recursive_let(DefsList, Expr, Env, Val) :-
    eval_recursive_defs(DefsList, Env, Env1),
    eval_recursive_defs(DefsList, Env1),
    eval(Expr, Env1, Val).
eval_recursive_defs([], Env, Env).
eval_recursive_defs([def(Id, _)|Defs], Env, Env1) :-
    eval_recursive_defs(Defs, [(Id, _)|Env], Env1).
eval_recursive_defs([], _).
eval_recursive_defs([def(Id, Expr)|Defs], Env) :-
    eval(Expr, Env, Val),
    ( member((Id, Val), Env) ->
	eval_recursive_defs(Defs, Env)
    ;   fail
    ).

do_op('+', V1, V2, V) :- V is V1 + V2.
do_op('-', V1, V2, V) :- V is V1 - V2.
do_op('*', V1, V2, V) :- V is V1 * V2.
do_op('/', V1, V2, V) :- V is V1 div V2.
do_op('%', V1, V2, V) :- V is V1 mod V2.
do_op('<', V1, V2, V) :- V1 < V2 -> V = 1 ; V = 0.
do_op('==', V1, V2, V) :- V1 =:= V2 -> V = 1 ; V = 0.

error(E) :-
    print_message(error, E),
    halt(1).

/**************************** Scanner **********************************/

:- use_module(library(pcre)).

tokenize("", []).
tokenize(Line, Toks) :-
    re_matchsub("^\\s+", Line, re_match{0: WS}, []),
    tokenize_rest(Line, WS, Toks).
tokenize(Line, Toks) :-
    re_matchsub("^#.+", Line, re_match{0: Comment}, []),
    tokenize_rest(Line, Comment, Toks).
tokenize(Line, [tok(int, Lexeme)|Toks]) :-
    re_matchsub("^\\d+", Line, re_match{0: Lexeme}, []),
    tokenize_rest(Line, Lexeme, Toks).
tokenize(Line, [tok(Kind, Lexeme)|Toks]) :-
    re_matchsub("^(?:&&|\\|\\||\\<\\=|\\>\\=|==|!=)", Line,
		re_match{0: Lexeme}, []),
    atom_string(Kind, Lexeme),
    tokenize_rest(Line, Lexeme, Toks).
tokenize(Line, [tok(Kind, Lexeme)|Toks]) :-
    re_matchsub("^(?:let\\*|[a-zA-Z_]\\w*)", Line, re_match{0: Lexeme}, []),
    ( ( atom_string(Kind, Lexeme),
        member(Kind, [if, in, then, else, lambda, let, letrec, 'let*'])
      ) ->
          true
      ;   Kind = id
    ),
    tokenize_rest(Line, Lexeme, Toks).
tokenize(Line, [tok(Atom, Lexeme)|Toks]) :-
    ( re_match("^\\s", Line)
    ; re_match("^#", Line)
    ; re_match("^\\d", Line)
    ; re_match("^(?:&&|\\|\\||\\<\\=|\\>\\=|==|!=)", Line)
    ; re_match("^(?:let\\*|[a-zA-Z_]\\w*)", Line)
    ) -> fail
    ; sub_string(Line, 0, 1, _, Lexeme),
      atom_string(Atom, Lexeme),
      tokenize_rest(Line, Lexeme, Toks).

tokenize_rest(Line, Lexeme, Toks) :-
    string_length(Lexeme, L),
    sub_string(Line, L, _, 0, Line1),
    tokenize(Line1, Toks).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%% main %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% used for evaluating a prj2-lang file specified by the first command-line
% argument and write result on stdout.

:- use_module(library(readutil)).
:- use_module(library(pprint)).
go([Path]) :-
    read_file_to_string(Path, Text, []),
    process(Text, Val),
    writeln(Val).

process(Text, Val) :-
    tokenize(Text, Toks),
    parse(Toks, Ast),
    %print_term(Ast, [nl(true)]),
    eval(Ast, Val).
    

main(Argv) :-

    length(Argv, 1) ->
	 go(Argv)
    ;    error(format('usage: prj2-lang.pro FILE_PATH', [])).

:-initialization(main, main).


