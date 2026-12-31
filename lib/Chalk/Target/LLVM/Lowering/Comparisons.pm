# ABOUTME: Lowers comparisons of numbers and of strings, <=>, cmp and !: machine numbers by one LLVM
# ABOUTME: compare, what a scalar holds by the runtime, exactly as perl's.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Node ();
use Chalk::Target::LLVM::Piece ();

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
        my $type = $piece->result->type;
        my $zero = $convert->make( $type, [], op => 'Const', type => $type, attr => { value => 0 } );
        return $piece->then($zero)->then( $convert->make( $type, [ $piece->result, $zero->result ], op => 'Cmp', type => 'i1', attr => { op => $how } ) );
    }

    # <=>: (x > y) - (x < y); where a scalar takes the answer, undef for a NaN, of which `ne`
    # holds and neither < nor >.
    method _num_cmp ( $may_be_undef, @operands ) {
        my $as    = $self->_common(@operands);
        my $piece = Chalk::Target::LLVM::Piece->new;
        my $add   = sub ($next) { $piece = $piece->then($next); return $next->result };
        my $minus = sub ( $x, $y ) { $add->( $convert->make( 'i64', [ $x, $y ], op => 'Arith', type => 'i64', attr => { op => 'sub' } ) ) };
        my @in    = map { $add->( $convert->as( $_, $as ) ) } @operands;
        my ( $gt, $lt ) = map { $add->( $convert->to( $self->_compare( $as, $_, @in ), 'i64' ) ) } qw(gt lt);
        my $order = $minus->( $gt, $lt );
        return $piece if !$may_be_undef || $as eq 'i64';
        my $ne    = $add->( $convert->to( $self->_compare( $as, 'ne', @in ), 'i64' ) );
        my $one   = $add->( $convert->make( 'i64', [], op => 'Const', type => 'i64', attr => { value => 1 } ) );
        my $nan   = $add->( $self->_compare( 'i64', 'eq', $minus->( $minus->( $ne, $gt ), $lt ), $one ) );
        my $undef = $add->( $convert->make( '%Slot', [], op => 'Undef', type => '%Slot' ) );
        my $boxed = $add->( $convert->as( $order, '%Slot' ) );
        my $either = Chalk::Target::LLVM::Node::_n( op => 'Select', type => '%Slot', inputs => [ $nan, $undef, $boxed ] );
        return $piece->then( Chalk::Target::LLVM::Piece->new( nodes => [$either], result => $either ) );
    }
}

1;
