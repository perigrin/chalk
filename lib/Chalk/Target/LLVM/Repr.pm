# ABOUTME: The LLVM type each node of a program is lowered to: a machine number where
# ABOUTME: that is exact, else a %Slot, read by its tag at run time. Worked out once; T1 is only read.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Analysis::Ranges              ();
use Chalk::MOP::Type                         ();
use Chalk::Target::LLVM::Lowering::Constants ();

# Types are settled here first, for the whole program; Convert then works from the type a node
# has. (ir-and-lowering.md: choosing one and converting to it is one decision -- made here.)
class Chalk::Target::LLVM::Repr {
    field $order :param;
    field $constants = Chalk::Target::LLVM::Lowering::Constants->new;
    field %type;    # refaddr of a node -> its LLVM type

    my %OF_STAMP = ( Int => 'i64', Num => 'double', Str => '%Str', Boolean => 'i1', Undef => '%Slot', Scalar => '%Slot' );

    ADJUST { $type{ refaddr($_) } = $self->_rule($_) for $order->nodes }

    method type ($node) { return $type{ refaddr($node) } }

    method _rule ($node) {
        my $op = $node->operation;
        my @in = map { $self->type($_) } $order->operands($node);
        return $self->_constant($node)            if $op eq 'Constant';
        return $self->_merge(@in)                 if $op eq 'Phi';
        return $self->_arithmetic( $node, @in )   if $op =~ /\A(?:Add|Subtract|Multiply)\z/;
        return $self->_divide( $node, @in )       if $op eq 'Divide';
        return 'i64'                              if $op eq 'Print';
        return '%Slot'                            if $op eq 'Power' || $op eq 'Increment';
        # (what a variable holds is what was stored last, by any part of the program)
        return '%Slot'                            if $op eq 'EntryDef' || $op eq 'EntryWrite';
        # (a string made of what a scalar holds may be tagged utf8)
        return ( grep { $_ eq '%Slot' } @in[ 0, $op eq 'Concat' ? 1 : 0 ] ) ? '%Slot' : '%Str' if $op eq 'Concat' || $op eq 'Repeat';
        return $self->_length( $node, $in[0] )    if $op eq 'Length';
        # (of a UV, an NV or a string, the runtime's)
        return '%Slot' if $op eq 'Modulo' && grep { $_ ne 'i64' } @in;
        # (a NaN is neither less, greater nor equal: undef)
        return '%Slot' if $op eq 'NumCmp' && $node->may_be_undef && grep { !/\Ai(?:64|1)\z/ } @in;
        if ( $op eq 'Negate' ) {
            return '%Slot' if $in[0] =~ /\A%/;
            # (-IV_MIN is a UV)
            return $self->_integer($node) if $in[0] eq 'i64' || $node->stamp_is('Int');    # static type
        }
        if ( $op eq 'Coerce' ) {
            return '%Slot' if $node->to_bytes;
            # A string of what a scalar holds may be tagged utf8; a number of it, or of a string, may be any.
            return '%Slot' if $node->stamp_is('Str') && $in[0] eq '%Slot';                 # static type
            return '%Slot' if $node->stamp_is('Num') && $in[0] =~ /\A%/;                   # static type
        }
        return $self->_of_stamp($node);
    }

    # A MERGE is what every way in is, each known by now as there are no loops; else a scalar.
    method _merge (@in) { return ( grep { $_ ne $in[0] } @in ) ? '%Slot' : $in[0] }

    # (of undef, undef)
    method _length ( $node, $in ) {
        return $in eq '%Slot' || $node->inputs->[0]->stamp_name =~ /\A(?:Undef|Maybe\[|Scalar\z|Unknown\z)/ ? '%Slot' : 'i64';    # static type
    }

    method _constant ($node) {
        # (1e15, whole as it is, is an NV: perl prints 1e+15)
        return 'double' if $node->const_type eq 'number' && $node->stamp_is(qw(Int Num));              # static type
        return '%Slot'  if defined $constants->uv_digits($node) || $constants->is_utf8($node);
        return 'double' if $node->stamp_name eq 'Int' && !Chalk::IR::Analysis::Ranges::decimal_is_iv( $node->value );
        return $self->_of_stamp($node);
    }

    # perl's integers stay integers until they overflow: an i64 where T1 proves they do not, a
    # double only where one operand is a number perl never reads as an integer.
    method _arithmetic ( $node, @in ) {
        return '%Slot' if grep { /\A%/ } @in;
        return $self->_integer($node) unless grep { $_ eq 'double' } @in;
        return ( grep { $self->_is_fraction($_) } $order->operands($node) ) ? 'double' : '%Slot';
    }

    # An integer past 2**53 may have perl's exact integer quotient, the runtime's; a double has none.
    method _divide ( $node, @in ) {
        my ($left) = $order->operands($node);
        return $self->_of_stamp($node) if $in[0] eq 'double';
        return $self->_of_stamp($node)
            if $in[0] eq 'i64' && Chalk::IR::Analysis::Ranges::int_within( $left, '-9007199254740992', '9007199254740992' );
        return '%Slot';
    }

    method _integer ($node) { return Chalk::IR::Analysis::Ranges::int_is_iv($node) ? 'i64' : '%Slot' }

    # A constant that is no whole number (0.5).
    method _is_fraction ($node) {
        return false unless $node->operation eq 'Constant' && defined $node->value;
        return false unless $node->value =~ /\A\s*[-+]?(?:\d+\.?\d*(?:[eE][-+]?\d+)?|\.\d+(?:[eE][-+]?\d+)?)\s*\z/;
        my $number = 0 + $node->value;
        return $number == $number && $number != int $number;
    }

    method _of_stamp ($node) {
        return '%Slot' if $node->stamp_is(qw(Unknown None Void));    # static type
        my $name = $node->stamp_name;
        return $OF_STAMP{$name} if exists $OF_STAMP{$name};
        # (Maybe[...], a reference, or one of several kinds)
        return '%Slot' if $name =~ /\AMaybe\[/ || $node->stamp && $node->stamp->is_subtype( Chalk::MOP::Type->named('Scalar') );
        die "T2: out of its slices (a value stamped $name (" . $node->operation . "))\n";
    }
}

1;
