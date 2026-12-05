:- use_module(library(macros)).
:- use_module(utils).
#import(utils).

file(Ext, F) :- input_file(#file, Ext, F).

parsed_data(Ext, Data) :-
    file(Ext, Filename),
    read_file_to_string(Filename, Text, []),
    split_string(Text, "\n", "\n\r", Lines),
    maplist(string_chars, Lines, Data).

matches(X, X).
matches('?', _).
matches(_, '?').

matches_list([], []).
matches_list([H1|T1], [H2|T2]) :-
    matches(H1, H2),
    matches_list(T1, T2).

chars_from(Barcode, Chars) :-
    list_to_set(Barcode, AllChars),
    delete(AllChars, '?', ValidChars),
    length(ValidChars, L),
    (
        L > 0
        -> Chars = ValidChars
        ;  Chars = ['r']
    ).

member_rev(L, E) :- member(E, L).

seq(Chars, Seq) :-
    length(Seq, N),
    N > 0,
    maplist(member_rev(Chars), Seq).

generates([], _).

generates(Barcode, Seq) :-
    length(Barcode, BarcodeLength),
    length(Seq, SeqLength),
    BarcodeLength > 0,
    BarcodeLength < SeqLength,
    prefix(S, Seq),
    length(S, BarcodeLength),
    matches_list(S, Barcode).

generates(Barcode, Seq) :-
    length(Barcode, BarcodeLength),
    length(Seq, SeqLength),
    BarcodeLength >= SeqLength,
    length(Prefix, SeqLength),
    append(Prefix, Suffix, Barcode),
    matches_list(Prefix, Seq),
    generates(Suffix, Seq).

instruction_for_barcode(Barcode, Seq) :-
    chars_from(Barcode, Chars),
    once((
        seq(Chars, Seq),
        generates(Barcode, Seq)
    )).

sum(A, B, C) :- C is A + B.

part1(Ext) :-
    parsed_data(Ext, Data),
    maplist(instruction_for_barcode, Data, Seqs),
    maplist(length, Seqs, Lengths),
    foldl(sum, Lengths, 0, Sum),
    format("Sum: ~w~n", [Sum]).

flat_data(Ext, Data) :-
    parsed_data(Ext, NestedData),
    append(NestedData, Data).

% pick one of rgb... against ? or matching itself, but dont pick if non-matching
pick_valid(?, ?, ?).
pick_valid(?, Valid, Valid).
pick_valid(Valid, ?, Valid).
pick_valid(Valid, Valid, Valid).

% a valid char is one that can go at position N, N + BlockSize, N + 2*BlockSize, ...
valid_char(_, Length, _, C, N, C) :-
    N > Length.

valid_char(List, Length, BlockSize, InChar, N, OutChar) :-
    N =< Length,
    nth1(N, List, ListChar),
    pick_valid(InChar, ListChar, NewChar),
    NewN is N + BlockSize,
    valid_char(List, Length, BlockSize, NewChar, NewN, OutChar).

% a valid blocksize has a valid char at every position
valid_blocksize(List, L, BlockSize) :-
    forall(between(1, BlockSize, N), valid_char(List, L, BlockSize, '?', N, _)).

part2(Ext) :-
    flat_data(Ext, Data),
    length(Data, L),

    once((
        between(1, L, BlockSize),
        valid_blocksize(Data, L, BlockSize)
    )),
    format("Block size: ~w~n", [BlockSize]).

all :- part1(input), part2(input), halt.
