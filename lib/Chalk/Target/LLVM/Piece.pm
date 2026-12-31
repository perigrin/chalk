# ABOUTME: What lowering one T1 node gives: LLVM nodes in order, the one that is its value, and what
# ABOUTME: they name in the module: string constants, globals. Never changed once made.
use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::Target::LLVM::Piece {
    field $nodes   :param :reader = [];
    field $result  :param :reader = undef;
    field $strings :param :reader = [];    # [ node, the attribute its number goes in, text, is its box wanted ], ... (the Assembler numbers them)
    field $globals :param :reader = [];    # [ a package variable's name, its LLVM symbol ], ...
}

1;
