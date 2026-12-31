# ABOUTME: Lowers a program: takes Order's blocks and nodes one by one, has a family lower each, and puts the
# ABOUTME: pieces together as a module's text. The one object here whose state changes as it goes.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Arithmetic  ();
use Chalk::Target::LLVM::Lowering::Comparisons ();
use Chalk::Target::LLVM::Lowering::Constants   ();
use Chalk::Target::LLVM::Lowering::Convert     ();
use Chalk::Target::LLVM::Lowering::Logic       ();
use Chalk::Target::LLVM::Lowering::Print       ();
use Chalk::Target::LLVM::Lowering::Strings     ();
use Chalk::Target::LLVM::Lowering::Variables   ();
use Chalk::Target::LLVM::Node                  ();
use Chalk::Target::LLVM::Order                 ();
use Chalk::Target::LLVM::Ownership             ();
use Chalk::Target::LLVM::Printer               ();
use Chalk::Target::LLVM::Repr                  ();

class Chalk::Target::LLVM::Assembler {
    field $ret :param;            # the program's Return
    field %family;                # T1 operation -> what lowers it
    field $order;
    field $repr;
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;
    field @blocks;                # LLVM blocks: { label, nodes, term }
    field %block;                 # refaddr of an Order::Block -> its LLVM block
    field %value;                 # refaddr of a T1 node -> the LLVM node that is its value
    field %string;                # a string constant -> its number
    field %boxed;                 # a string constant -> its box is wanted
    field %global;                # a package variable's name -> its LLVM symbol

    ADJUST {
        for my $family (
            Chalk::Target::LLVM::Lowering::Arithmetic->new,
            Chalk::Target::LLVM::Lowering::Comparisons->new,
            Chalk::Target::LLVM::Lowering::Constants->new,
            Chalk::Target::LLVM::Lowering::Logic->new,
            Chalk::Target::LLVM::Lowering::Print->new,
            Chalk::Target::LLVM::Lowering::Strings->new,
            Chalk::Target::LLVM::Lowering::Variables->new,
        ) {
            $family{$_} = $family for $family->ops;
        }
        $order = Chalk::Target::LLVM::Order->new( ret => $ret, ops => \%family );
        $repr  = Chalk::Target::LLVM::Repr->new( order => $order );
        my @order = $order->blocks;
        for my $from (@order) {
            push @blocks, { label => @blocks ? 'b' . @blocks : 'entry', nodes => [], term => ['ret'] };
            $block{ refaddr($from) } = $blocks[-1];
        }
        # argv, saved for the runtime
        $self->_append( $blocks[0], Chalk::Target::LLVM::Node::_n( op => 'SaveArgs', type => 'void' ) );
        my %before;                # refaddr of an Order::Block -> those that go to it
        for my $from (@order) {
            $self->_merge( $from, $_, $before{ refaddr($from) }->@* ) for $from->phis;
            $self->_lower( $from, $_ ) for $from->nodes;
            $self->_end($from);
            push $before{ refaddr($_) }->@*, $from for $from->next;
        }
    }

    method _lower ( $from, $node ) {
        my @operands = map { $value{ refaddr($_) } } $order->operands($node);
        my $lowering = $family{ $node->operation };
        $value{ refaddr($node) } = $self->_put( $from, $lowering->lower( $node, $repr->type($node), @operands ) );
        return;
    }

    # A merge: each way's value, made the merge's type at the end of the block it comes from.
    method _merge ( $into, $phi, @from ) {
        my $type = $repr->type($phi);
        my @in   = map { $self->_put( $_, $convert->as( $value{ refaddr( $order->way( $phi, $_ ) ) }, $type ) ) } @from;
        my @ends = map { $block{ refaddr($_) } } @from;
        my $made = Chalk::Target::LLVM::Node::_n( op => 'Phi', type => $type, inputs => \@in, attr => { from => \@ends } );
        $self->_append( $block{ refaddr($into) }, $made );
        $value{ refaddr($phi) } = $made;
        return;
    }

    # How a block ends: the program's end, or on to one block or to one of two.
    method _end ($from) {
        my @next = map { $block{ refaddr($_) } } $from->next or return;
        my @term = ( 'br', @next );
        if ( my $test = $from->test ) {
            my $truth = $self->_put( $from, $convert->as( $value{ refaddr($test) }, 'i1' ) );
            @term = ( 'condbr', $truth, @next );
        }
        $block{ refaddr($from) }->{term} = \@term;
        return;
    }

    # text() -> the LLVM module.
    method text () {
        # (borrows: nothing lowered here runs the program's own code)
        Chalk::Target::LLVM::Ownership->new( blocks => \@blocks, borrows => 1 )->place;
        return Chalk::Target::LLVM::Printer::print_module( { fn => { blocks => \@blocks }, strs => \%string, boxed => \%boxed, globals => \%global } );
    }

    # _put($from, $piece) -> its value: the piece is next in $from's LLVM block, its strings numbered and its globals noted.
    method _put ( $from, $piece ) {
        $self->_append( $block{ refaddr($from) }, $piece->nodes->@* );
        for my $wanted ( $piece->strings->@* ) {
            my ( $node, $attribute, $text, $box ) = @$wanted;
            $string{$text} //= keys %string;
            $boxed{$text} = true if $box;
            $node->set_string_id( $attribute, $string{$text} );
        }
        for my $its ( $piece->globals->@* ) { $global{ $its->[0] } = $its->[1] }
        return $piece->result;
    }

    method _append ( $to, @nodes ) { push $to->{nodes}->@*, @nodes; return }
}

1;
