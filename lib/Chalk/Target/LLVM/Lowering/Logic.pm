# ABOUTME: Lowers `defined`, which is also what a `//` made a branch asks of its left side. (The branches
# ABOUTME: themselves are Order's and the Assembler's; `!` and the comparisons are Comparisons'.)
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();

class Chalk::Target::LLVM::Lowering::Logic {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    method ops () { return 'Defined' }

    method lower ( $node, $type, $operand ) {
        return $convert->to( $convert->make( '%Slot', [$operand], op => 'Defined', type => 'i1' ), $type );
    }
}

1;
