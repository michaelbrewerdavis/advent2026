:- use_module(library(macros)).

% Define #file to expand to the current file path
#define(file, File) :-
    macro_position(File:_:_).

input_file(Ext, Filename) :-
    file_base_name(#file, Current),
    file_name_extension(Base, _, Current),
    file_name_extension(Base, Ext, Filename).

input_data(Ext, Text) :-
    input_file(Ext, Filename),
    read_file_to_string(Filename, Text, []).

parsed_data(Ext, Data) :-
    input_data(Ext, Text),
    split_string(Text, "\n", "\n\r", Lines),
    maplist(string_chars, Lines, Data).

point(Data, X-Y) :-
    nth1(Y, Data, Row),
    nth1(X, Row, Char),
    Char = '#'.

plain_square(A-B, C-D, W-X, Y-Z) :-
    A < C,
    B < D,
    A - C =:= B - D,
    W-X = A-D,
    Y-Z = C-B.

before(A-_, C-_) :- A < C.
before(A-B, C-D) :- A =:= C, B < D.

skew_square(A-B, C-D, W-X, Y-Z) :-
    before(A-B, C-D),
    DX = C - A,
    DY = D - B,
    W is A - DY,
    X is B + DX,
    Y is C - DY,
    Z is D + DX,
    before(A-B, W-X).

:- meta_predicate square(?, 4, ?, ?, ?, ?).

square(Data, SquareRelation, A-B, C-D, W-X, Y-Z) :-
    point(Data, A-B),
    point(Data, C-D),
    call(SquareRelation, A-B, C-D, W-X, Y-Z),
    point(Data, W-X),
    point(Data, Y-Z).

:- meta_predicate count_solutions(?, 4, ?).

count_solutions(Data, SquareRelation, Count) :-
    findall(A-B-C-D-W-X-Y-Z, square(Data, SquareRelation, A-B, C-D, W-X, Y-Z), Solutions),
    length(Solutions, Count).

:- meta_predicate part(4, ?).

part(Relation, Ext) :-
    parsed_data(Ext, Data),
    count_solutions(Data, Relation, Count),
    format("Count: ~w~n", [Count]).

part1 :-
    part(plain_square, 'input').
part2 :-
    part(skew_square, 'input').
all :- part1, part2, halt.
