:- module(utils, [input_file/3]).
:- use_module(library(macros)).

% Define #file to expand to the current file path
#define(file, File) :-
    macro_position(File:_:_).

input_file(File, Ext, Filename) :-
    file_base_name(File, Current),
    file_name_extension(Base, _, Current),
    file_name_extension(Base, Ext, Filename).
