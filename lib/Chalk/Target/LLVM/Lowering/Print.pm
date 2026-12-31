# ABOUTME: Lowers a print to STDOUT: one Print for each operand, in order; its value is 1, as
# ABOUTME: perl's is. A print to a filehandle is refused by name.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Sequence          ();

class Chalk::Target::LLVM::Lowering::Print {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    method ops () { return 'Print' }

    method lower ( $node, $type, @operands ) {
        die "T2: out of its slices (a print to a filehandle)\n" if $node->has_filehandle;
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        $sequence->take( $convert->make( '%Str', [$_], op => 'Print', type => 'void', attr => { fd => 1 } ) ) for @operands;
        my $one = $sequence->add( op => 'Const', type => 'i64', attr => { value => 1 } );
        return $sequence->piece( $sequence->take( $convert->as( $one, $type ) ) );
    }
}

1;
