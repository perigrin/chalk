# ABOUTME: Lowers a read of a package scalar, and a store to one: a load and a store at its global's
# ABOUTME: address. Refuses, by name, the variables whose reads or stores mean more than that.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Sequence          ();

class Chalk::Target::LLVM::Lowering::Variables {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    method ops () { return qw(EntryDef EntryWrite) }

    # (Order leaves out a store's target: it is a place, whose address is made here)
    method lower ( $node, $type, @operands ) {
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        if ( $node->operation eq 'EntryDef' ) {
            my $address = $self->_address( $sequence, $node );
            # (Schedule places a read by the store before it)
            $self->_refuse( $self->_spelled($node) . ' read at no one point' ) unless blessed( $node->memory_operand );
            return $sequence->piece( $sequence->add( op => 'MopLoad', type => '%Slot', inputs => [$address] ) );
        }
        my $target = $node->inputs->[0];
        $self->_refuse( 'a glob assigned a reference: ' . $self->_spelled($target) ) if $node->binds;
        my $value   = $sequence->take( $convert->as( $operands[0], '%Slot' ) );
        my $address = $self->_address( $sequence, $target );
        $sequence->add( op => 'MopStore', type => 'void', inputs => [ $address, $value ] );
        return $sequence->piece($value);
    }

    method _address ( $sequence, $variable ) {
        my $name = $self->_spelled($variable);
        $self->_refuse($name) if $variable->operation ne 'EntryDef' || $variable->sigil ne '$';
        # ($_ and $@ are package scalars to T1; the runtime and a foreach write them)
        $self->_refuse("the special variable $name")
            if !$variable->is_package_scalar || $variable->symbol =~ /\A[_\@]\z/ || defined $variable->metaobject_class;
        return $sequence->add( op => 'GAddr', type => '%Slot*', attr => { global => $sequence->global( $variable->qualified_name ) } );
    }

    # _spelled($variable) -> its name as a program has it: $x is $main::x, but $_ and $! are themselves.
    method _spelled ($variable) {
        return 'the operation ' . $variable->operation unless $variable->operation eq 'EntryDef';
        my $symbol = $variable->symbol;
        return $variable->sigil . $variable->qualified_name if $variable->sigil ne '$' || $variable->is_package_scalar && $symbol !~ /\A[_\@]\z/;
        return '$^' . chr( ord($symbol) + 64 ) if length $symbol && ord($symbol) < 32;
        return '$' . $symbol;
    }

    method _refuse ($why) { die "T2: out of its slices ($why)\n" }
}

1;
