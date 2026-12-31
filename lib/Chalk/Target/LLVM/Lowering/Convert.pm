# ABOUTME: Makes an LLVM node over operands brought to one type, and converts a value from one type
# ABOUTME: to another: the glue the families of lowering share. Each answer is a Piece.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Node    ();
use Chalk::Target::LLVM::Piece   ();
use Chalk::Target::LLVM::Printer ();

class Chalk::Target::LLVM::Lowering::Convert {
    # as($node, $type) -> its value as $type: nothing where it is one already.
    method as ( $node, $type ) {
        my $from = $node->type;
        return Chalk::Target::LLVM::Piece->new( result => $node ) if $from eq $type;
        # A STRING CONSTANT AS A SCALAR is one box the program holds: nothing writes into a box.
        if ( $node->op eq 'ConstStr' && $type eq '%Slot' ) {
            my $text = $node->attr->{value};
            my $box  = Chalk::Target::LLVM::Node::_n( op => 'ConstBox', type => $type, attr => { value => $text } );
            return Chalk::Target::LLVM::Piece->new( nodes => [$box], result => $box, strings => [ [ $box, $text, true ] ] );
        }
        die "T2: out of its slices (a conversion $from -> $type)\n" unless exists $Chalk::Target::LLVM::Printer::CONVERT{"$from>$type"};
        return $self->_made( op => 'Convert', type => $type, inputs => [$node], attr => { from => $from } );
    }

    # make($as, \@operands, %node) -> the node %node says, over the operands each as $as.
    # Where it has a message (msg: what it dies with), the message is a string to number.
    method make ( $as, $operands, %node ) {
        my $before = Chalk::Target::LLVM::Piece->new;
        my @inputs;
        for my $operand (@$operands) {
            $before = $before->then( $self->as( $operand, $as ) );
            push @inputs, $before->result;
        }
        return $before->then( $self->_made( %node, inputs => \@inputs ) );
    }

    # to($piece, $type) -> it, its value then as $type.
    method to ( $piece, $type ) { return $piece->then( $self->as( $piece->result, $type ) ) }

    method _made (%node) {
        my $made    = Chalk::Target::LLVM::Node::_n(%node);
        my $message = $made->attr->{msg};
        return Chalk::Target::LLVM::Piece->new(
            nodes   => [$made],
            result  => $made,
            strings => defined $message ? [ [ $made, $message, false ] ] : [],
        );
    }
}

1;
