# ABOUTME: Lowers arithmetic -- + - * / % **, negation, ++ -- and the coercions to a number or a string: on
# ABOUTME: machine numbers where the type says so, else by the runtime on what a scalar holds.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Sequence          ();

class Chalk::Target::LLVM::Lowering::Arithmetic {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    my %ARITH = ( Add => 'add', Subtract => 'sub', Multiply => 'mul' );

    method ops () { return ( sort( keys %ARITH ), qw(Divide Modulo Negate Power Increment Coerce) ) }

    method lower ( $node, $type, @operands ) {
        my $op = $node->operation;
        return $self->_coerce( $node, $type, @operands ) if $op eq 'Coerce';
        die "T2: out of its slices (a $op under `use integer`)\n" if $node->can('integer') && $node->integer;
        return $self->_divide( $node, $type, @operands ) if $op eq 'Divide';
        return $self->_modulo( $node, $type, @operands ) if $op eq 'Modulo';
        return $self->_negate( $type, @operands )        if $op eq 'Negate';
        # (an integer to a power is one where it is small enough; ++ of "az" is "ba": the runtime's)
        return $convert->to( $convert->make( '%Slot', \@operands, op => 'Pow', type => '%Slot' ), $type ) if $op eq 'Power';
        return $convert->to( $convert->make( '%Slot', \@operands, op => 'SlotStep', type => '%Slot', attr => { op => 'inc' } ), $type ) if $op eq 'Increment';
        # (an i64 only where T1 proves the result an IV, a double only of a number perl never reads as an integer: Repr's)
        return $convert->make( $type, \@operands, op => $type eq '%Slot' ? 'SlotArith' : 'Arith', type => $type, attr => { op => $ARITH{$op} } );
    }

    # PERL DIVIDES AS NUMBERS -- two integers whose quotient is exact, as integers: the runtime's.
    method _divide ( $node, $type, @operands ) {
        die "T2: out of its slices (a Divide typed Int)\n" if $type eq 'i64';    # (7/2 is 3.5: T1's error)
        my %dies = ( attr => { msg => 'Illegal division by zero' . $self->_where($node) } );
        return $convert->make( '%Slot', \@operands, op => 'SlotDiv', type => '%Slot', %dies ) if $type eq '%Slot';
        return $convert->to( $convert->make( 'double', \@operands, op => 'Div', type => 'double', %dies ), $type );
    }

    # PERL'S % IS OF INTEGERS, its sign the right side's.
    method _modulo ( $node, $type, @operands ) {
        my %dies = ( attr => { msg => 'Illegal modulus zero' . $self->_where($node) } );
        return $convert->make( 'i64', \@operands, op => 'Mod', type => 'i64', %dies ) if $type eq 'i64';
        return $convert->to( $convert->make( '%Slot', \@operands, op => 'SlotMod', type => '%Slot', %dies ), $type );
    }

    method _negate ( $type, $operand ) {
        return $convert->to( $convert->make( '%Slot', [$operand], op => 'SlotNeg', type => '%Slot' ), $type ) if $type ne 'i64';
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        my $zero     = $sequence->add( op => 'Const', type => 'i64', attr => { value => 0 } );
        return $sequence->piece( $sequence->take( $convert->make( 'i64', [ $zero, $operand ], op => 'Arith', type => 'i64', attr => { op => 'sub' } ) ) );
    }

    method _coerce ( $node, $type, $operand ) {
        my $from = $node->inputs->[0];
        die "T2: out of its slices (a coercion to Undef)\n" if $node->to_repr eq 'Undef';
        die "T2: out of its slices (a coercion of a glob)\n" if $from->operation eq 'Constant' && $from->const_type eq 'glob';
        return $convert->to( $convert->make( '%Slot', [$operand], op => 'AsBytes', type => '%Slot' ), $type ) if $node->to_bytes;
        if ( $type eq '%Slot' ) {
            return $convert->make( $type, [$operand], op => 'Numify',    type => $type ) if $node->stamp_is('Num');    # static type
            return $convert->make( $type, [$operand], op => 'Stringify', type => $type ) if $node->stamp_is('Str');    # static type
        }
        return $convert->as( $operand, $type );
    }

    method _where ($node) { return ' at ' . ( $node->file // '-' ) . ' line ' . ( $node->line // 0 ) . ".\n" }
}

1;
