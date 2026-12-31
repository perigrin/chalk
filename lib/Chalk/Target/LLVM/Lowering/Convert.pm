# ABOUTME: Makes an LLVM node over operands brought to one type, and converts a value from one type
# ABOUTME: to another: the glue the families of lowering share. Each answer is a Piece.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Printer  ();
use Chalk::Target::LLVM::Sequence ();

class Chalk::Target::LLVM::Lowering::Convert {
    # as($node, $type) -> its value as $type: nothing where it is one already.
    method as ( $node, $type ) {
        my $from     = $node->type;
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        return $sequence->piece($node) if $from eq $type;
        # A STRING CONSTANT AS A SCALAR is one box the program holds: nothing writes into a box.
        if ( $node->op eq 'ConstStr' && $type eq '%Slot' ) {
            my $text = $node->attr->{value};
            my $box  = $sequence->add( op => 'ConstBox', type => $type, attr => { value => $text } );
            return $sequence->piece( $sequence->string( $box, 'id', $text, true ) );
        }
        die "T2: out of its slices (a conversion $from -> $type)\n" unless exists $Chalk::Target::LLVM::Printer::CONVERT{"$from>$type"};
        return $sequence->piece( $sequence->add( op => 'Convert', type => $type, inputs => [$node], attr => { from => $from } ) );
    }

    # make($as, \@operands, %node) -> the node %node says, over the operands each as $as.
    # Where it has a message (msg: what it dies with), the message is a string to number.
    method make ( $as, $operands, %node ) {
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        my @inputs   = map { $sequence->take( $self->as( $_, $as ) ) } @$operands;
        my $made     = $sequence->add( %node, inputs => \@inputs );
        my $message  = $made->attr->{msg};
        $sequence->string( $made, 'id', $message ) if defined $message;
        return $sequence->piece($made);
    }

    # to($piece, $type) -> it, its value then as $type.
    method to ( $piece, $type ) {
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        my $value    = $sequence->take($piece);
        return $sequence->piece( $sequence->take( $self->as( $value, $type ) ) );
    }
}

1;
