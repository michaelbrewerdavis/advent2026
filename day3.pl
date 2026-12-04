:- set_prolog_flag(double_quotes, chars).
:- use_module(library(dcg/basics)).

sample(Text) :-
    Text = "#...#
.....
.....
.....
#...#".

parsed_data(Text, Data) :-
    split_string(Text, "\n", "\n\r", Lines),
    maplist(string_chars, Lines, Data).

point(X-Y, Data) :-
    length(Data, Height),
    between(1, Height, Y),
    nth1(Y, Data, Row),
    length(Row, Width),
    between(1, Width, X),
    nth1(X, Row, Char),
    Char = '#'.

square(A-B, C-D, Data) :-
    point(A-B, Data),
    point(C-D, Data),
    A < C,
    B < D,
    point(A-D, Data),
    point(C-B, Data).
