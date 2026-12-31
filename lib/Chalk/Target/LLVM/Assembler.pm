# ABOUTME: Lowers a program: takes Order's nodes one by one, has a family lower each, and puts the
# ABOUTME: pieces together as a module's text. The one object here whose state changes as it goes.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Arithmetic  ();
use Chalk::Target::LLVM::Lowering::Comparisons ();
use Chalk::Target::LLVM::Lowering::Constants   ();
use Chalk::Target::LLVM::Lowering::Print       ();
use Chalk::Target::LLVM::Node                  ();
use Chalk::Target::LLVM::Order                 ();
use Chalk::Target::LLVM::Ownership             ();
use Chalk::Target::LLVM::Piece                 ();
use Chalk::Target::LLVM::Printer               ();
use Chalk::Target::LLVM::Repr                  ();

class Chalk::Target::LLVM::Assembler {
    field $ret :param;            # the program's Return
    field %family;                # T1 operation -> what lowers it
    field $order;
    field $repr;
    field @nodes;                 # the one block's LLVM nodes
    field %value;                 # refaddr of a T1 node -> the LLVM node that is its value
    field %string;                # a string constant -> its number
    field %boxed;                 # a string constant -> its box is wanted

    ADJUST {
        for my $family (
            Chalk::Target::LLVM::Lowering::Arithmetic->new,
            Chalk::Target::LLVM::Lowering::Comparisons->new,
            Chalk::Target::LLVM::Lowering::Constants->new,
            Chalk::Target::LLVM::Lowering::Print->new,
        ) {
            $family{$_} = $family for $family->ops;
        }
        $order = Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%family );
        $repr  = Chalk::Target::LLVM::Repr->new( order => $order );
        # argv, saved for the runtime
        $self->_append( Chalk::Target::LLVM::Piece->new( nodes => [ Chalk::Target::LLVM::Node::_n( op => 'SaveArgs', type => 'void' ) ] ) );
        for my $node ( $order->nodes ) {
            my @operands = map { $value{ refaddr($_) } } $order->operands($node);
            my $lowering = $family{ $node->operation };
            my $piece    = $lowering->lower( $node, $repr->type($node), @operands );
            $self->_append($piece);
            $value{ refaddr($node) } = $piece->result;
        }
    }

    # text() -> the LLVM module.
    method text () {
        my $blocks = [ { label => 'entry', nodes => [@nodes], term => ['ret'] } ];
        # (borrows: nothing lowered here runs the program's own code)
        Chalk::Target::LLVM::Ownership->new( blocks => $blocks, borrows => 1 )->place;
        return Chalk::Target::LLVM::Printer::print_module( { fn => { blocks => $blocks }, strs => \%string, boxed => \%boxed } );
    }

    method _append ($piece) {
        push @nodes, $piece->nodes->@*;
        for my $wanted ( $piece->strings->@* ) {
            my ( $node, $attribute, $text, $box ) = @$wanted;
            $string{$text} //= keys %string;
            $boxed{$text} = true if $box;
            $node->set_string_id( $attribute, $string{$text} );
        }
        return;
    }
}

1;
