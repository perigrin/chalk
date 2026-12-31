# ABOUTME: A straight-line program's T1 nodes in the order they are lowered: operands first, and
# ABOUTME: what is pinned (a print, a division that may die) where it runs. Refuses all others.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Loader ();

# One chain of control: no arms or loops, so nothing of Schedule.pm's placement is needed yet.
class Chalk::Target::LLVM::Order {
    field $ret :param;    # the program's Return
    field $ops :param;            # { T1 operation that some family lowers => true }
    field @nodes :reader;

    my $NUMERIC = qr/\A(?:Add|Subtract|Multiply|Divide|Modulo|Num\w+)\z/;
    my $NO_CODE = qr/\A(?:Start|MemStart|Return)\z/;

    ADJUST {
        for my $phase (@Chalk::IR::Loader::PHASE_GRAPHS) { $self->_refuse("a $phase->[0] block") }
        my %listed;
        for my $pinned ( $self->_chain ) {
            my @todo = ($pinned);
            while (@todo) {
                my $node = $todo[-1];
                if ( $listed{ refaddr($node) } ) { pop @todo; next }
                $self->_refuse( 'the operation ' . $node->operation ) unless $ops->{ $node->operation } || $node->operation =~ $NO_CODE;
                if ( my @first = grep { !$listed{ refaddr($_) } } $self->operands($node) ) {
                    push @todo, reverse @first;
                    next;
                }
                $listed{ refaddr($node) } = true;
                push @nodes, $node unless $node->operation =~ $NO_CODE;
                pop @todo;
            }
        }
    }

    # operands($node) -> the T1 nodes whose values it reads. A numeric op makes its own numbers,
    # so it reads through a coercion to one.
    method operands ($node) {
        return $node->inputs->@* unless $node->operation =~ $NUMERIC;
        my @operands;
        for my $input ( $node->inputs->@* ) {
            my $operand = $input;
            $operand = $operand->inputs->[0] while $operand->operation eq 'Coerce' && $operand->stamp_is(qw(Int Num));    # static type
            push @operands, $operand;
        }
        return @operands;
    }

    # The control chain, Start first and the Return last.
    method _chain () {
        my $node  = $ret;
        my @chain = ($ret);
        while ( $node->operation ne 'Start' ) {
            my $before = $node->control_in;
            $self->_refuse( 'control that is not one straight line: a ' . $node->operation ) unless blessed($before);
            # (another Return there is not this program's: a graph built over an earlier one)
            my @after = grep { $_->operation ne 'Return' || refaddr($_) == refaddr($ret) } $before->successors;
            $self->_refuse( 'a control node with ' . @after . ' successors' ) if @after > 1;
            push @chain, $before;
            $node = $before;
        }
        return reverse @chain;
    }

    method _refuse ($why) { die "T2: out of its slices ($why)\n" }
}

1;
