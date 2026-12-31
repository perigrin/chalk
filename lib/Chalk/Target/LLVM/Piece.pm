# ABOUTME: What lowering one T1 node gives: LLVM nodes in order, the one that is its value, and the
# ABOUTME: string constants they print, which only the Assembler can number. Never changed once made.
use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::Target::LLVM::Piece {
    field $nodes   :param :reader = [];
    field $result  :param :reader = undef;
    field $strings :param :reader = [];    # [ node, text, is the string's box wanted ], ...

    # then($next) -> both, this one first, with $next's value.
    method then ($next) {
        return Chalk::Target::LLVM::Piece->new(
            nodes   => [ $nodes->@*, $next->nodes->@* ],
            result  => $next->result,
            strings => [ $strings->@*, $next->strings->@* ],
        );
    }
}

1;
