# ABOUTME: Lowers comparisons of numbers and of strings, <=>, cmp and !: machine numbers by one LLVM
# ABOUTME: compare, what a scalar holds by the runtime, exactly as perl's.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Sequence          ();

class Chalk::Target::LLVM::Lowering::Comparisons {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    my %NUMBERS = ( NumLt => 'lt', NumGt => 'gt', NumLe => 'le', NumGe => 'ge', NumEq => 'eq', NumNe => 'ne' );
    my %STRINGS = ( StrEq => 'eq', StrNe => 'ne', StrLt => 'lt', StrGt => 'gt', StrLe => 'le', StrGe => 'ge' );

    method ops () { return ( sort( keys %NUMBERS, keys %STRINGS ), qw(NumCmp StrCmp Not) ) }

    method lower ( $node, $type, @operands ) {
        my $op = $node->operation;
        die "T2: out of its slices (a $op under `use integer`)\n" if $node->can('integer') && $node->integer;
        my $answer = $op eq 'Not' ? $self->_against_zero( $convert->as( $operands[0], 'i1' ), 'eq' )
            : $op eq 'NumCmp'     ? $self->_num_cmp( $type eq '%Slot' && $node->may_be_undef, @operands )
            : $NUMBERS{$op}       ? $self->_compare( $self->_common(@operands), $NUMBERS{$op}, @operands )
            : $op eq 'StrCmp'     ? $self->_str_cmp(@operands)
            :                       $self->_against_zero( $self->_str_cmp(@operands), $STRINGS{$op} );
        return $convert->to( $answer, $type );
    }

    # The type two numbers are compared as: i64s as integers, an i64 and a double as doubles
    # (exact: perl reads a double as an integer only below 2**53), what a scalar holds as it is.
    method _common (@operands) {
        return '%Slot' if grep { $_->type =~ /\A%/ } @operands;
        return ( grep { $_->type ne 'i64' } @operands ) ? 'double' : 'i64';
    }

    method _compare ( $as, $how, @operands ) {
        return $convert->make( $as, \@operands, op => $as eq '%Slot' ? 'SlotNumCmp' : 'Cmp', type => 'i1', attr => { op => $how } );
    }

    # -1, 0 or 1, bytewise, a shorter prefix first; of scalars, by their characters.
    method _str_cmp (@operands) {
        return $convert->make( '%Slot', \@operands, op => 'StrCmpS', type => 'i64' ) if grep { $_->type eq '%Slot' } @operands;
        return $convert->make( '%Str', \@operands, op => 'StrCmp', type => 'i64' );
    }

    # $piece's value compared with the 0 of its type.
    method _against_zero ( $piece, $how ) {
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        my $value    = $sequence->take($piece);
        my $zero     = $sequence->add( op => 'Const', type => $value->type, attr => { value => 0 } );
        return $sequence->piece( $sequence->add( op => 'Cmp', type => 'i1', inputs => [ $value, $zero ], attr => { op => $how } ) );
    }

    # <=>: (x > y) - (x < y); where a scalar takes the answer, undef for a NaN, of which `ne`
    # holds and neither < nor >.
    method _num_cmp ( $may_be_undef, @operands ) {
        my $as       = $self->_common(@operands);
        my $sequence = Chalk::Target::LLVM::Sequence->new;
        my @in       = map { $sequence->take( $convert->as( $_, $as ) ) } @operands;
        my ( $gt, $lt ) = map { $sequence->take( $convert->to( $self->_compare( $as, $_, @in ), 'i64' ) ) } qw(gt lt);
        my $order = $sequence->add( $self->_minus( $gt, $lt ) );
        return $sequence->piece($order) if !$may_be_undef || $as eq 'i64';
        my $ne    = $sequence->take( $convert->to( $self->_compare( $as, 'ne', @in ), 'i64' ) );
        my $not   = $sequence->add( $self->_minus( $sequence->add( $self->_minus( $ne, $gt ) ), $lt ) );
        my $one   = $sequence->add( op => 'Const', type => 'i64', attr => { value => 1 } );
        my $nan   = $sequence->add( op => 'Cmp', type => 'i1', inputs => [ $not, $one ], attr => { op => 'eq' } );
        my $undef = $sequence->add( op => 'Undef', type => '%Slot' );
        my $boxed = $sequence->take( $convert->as( $order, '%Slot' ) );
        return $sequence->piece( $sequence->add( op => 'Select', type => '%Slot', inputs => [ $nan, $undef, $boxed ] ) );
    }

    method _minus ( $x, $y ) { return ( op => 'Arith', type => 'i64', inputs => [ $x, $y ], attr => { op => 'sub' } ) }
}

1;
