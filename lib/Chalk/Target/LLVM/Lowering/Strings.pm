# ABOUTME: Lowers what makes or measures a string: `.`, `x` and length. Of bytes where every operand is
# ABOUTME: bytes; else by the runtime, which reads the tag of what a scalar holds.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Sequence          ();

class Chalk::Target::LLVM::Lowering::Strings {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    method ops () { return qw(Concat Length Repeat) }

    method lower ( $node, $type, @operands ) {
        my $op = $node->operation;
        return $convert->to( $self->_concat(@operands), $type ) if $op eq 'Concat';
        return $convert->to( $self->_length( $type, @operands ), $type ) if $op eq 'Length';
        die "T2: out of its slices (a list repeated)\n" if $node->stamp_is(qw(List Array));    # static type
        return $convert->to( $self->_repeat(@operands), $type );
    }

    method _concat (@operands) {
        return $convert->make( '%Slot', \@operands, op => 'ConcatS', type => '%Slot' ) if grep { $_->type eq '%Slot' } @operands;
        return $convert->make( '%Str', \@operands, op => 'Concat', type => '%Str' );
    }

    # In characters; undef of undef, where the type leaves room for it.
    method _length ( $type, $operand ) {
        return $convert->make( '%Slot', [$operand], op => 'SlotLength', type => '%Slot' ) if $type eq '%Slot';
        return $convert->make( '%Str', [$operand], op => 'StrLen', type => 'i64' );
    }

    method _repeat ( $text, $times ) {
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        # (of a scalar: its bytes, tagged as UTF-8 where they are)
        my $bytes = $text->type eq '%Slot' ? $sequence->add( op => 'SlotUstr', type => '%Str', inputs => [$text] ) : $sequence->take( $convert->as( $text, '%Str' ) );
        my $count = $sequence->take( $convert->as( $times, 'i64' ) );
        return $sequence->piece( $sequence->add( op => 'Repeat', type => '%Str', inputs => [ $bytes, $count ] ) );
    }
}

1;
