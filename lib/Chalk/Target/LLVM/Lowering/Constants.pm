# ABOUTME: Lowers a constant: an integer, a number, a string, a boolean or undef. Any other kind (a
# ABOUTME: regex, a reference, a glob, code) is refused by name.
use 5.42.0;
use utf8;
use experimental 'class';

use Chalk::IR::Analysis::Ranges             ();
use Chalk::Target::LLVM::Lowering::Convert ();
use Chalk::Target::LLVM::Node              ();
use Chalk::Target::LLVM::Piece             ();

class Chalk::Target::LLVM::Lowering::Constants {
    field $convert = Chalk::Target::LLVM::Lowering::Convert->new;

    method ops () { return 'Constant' }

    # uv_digits($constant) -> the digits of an integer past IV_MAX that a UV holds, else undef.
    # Asked of its digits, never of an NV, which rounds past 2**53.
    method uv_digits ($constant) {
        return undef unless $constant->const_type eq 'integer';
        my ($digits) = ( $constant->value // '' ) =~ /\A\+?0*(\d+)\z/ or return undef;
        return undef if Chalk::IR::Analysis::Ranges::decimal_is_iv($digits);
        return undef if length $digits > 20 || length $digits == 20 && $digits gt '18446744073709551615';
        return $digits;
    }

    # is_utf8($constant) -> a string perl keeps as UTF-8.
    method is_utf8 ($constant) { return $constant->const_type eq 'string' && $constant->is_utf8 }

    method lower ( $constant, $type ) {
        my ( $kind, $value ) = ( $constant->const_type, $constant->value );
        die "T2: out of its slices (a $kind constant)\n" unless $kind =~ /\A(?:integer|number|string|boolean|undef)\z/;
        if ( defined( my $digits = $self->uv_digits($constant) ) ) {
            return $convert->to( $convert->make( '%Slot', [], op => 'ConstUV', type => '%Slot', attr => { value => $digits } ), $type );
        }
        if ( $self->is_utf8($constant) ) {
            utf8::encode( my $bytes = $value );
            return $convert->to( $self->_string( 'ConstUtf8', '%Slot', $bytes ), $type );
        }
        if ( $type eq '%Slot' ) {
            die "T2: out of its slices (a $kind constant typed as any scalar)\n" if defined $value;
            return $convert->make( $type, [], op => 'Undef', type => $type );
        }
        return $self->_string( 'ConstStr', $type, $value ) if $type eq '%Str';
        die "T2: out of its slices (an integer constant past what an i64 holds)\n"
            if $type eq 'i64' && $value =~ /\A[-+]?\d+\z/ && !Chalk::IR::Analysis::Ranges::decimal_is_iv($value);
        return $convert->make( $type, [], op => 'Const', type => $type, attr => { value => $value } );
    }

    method _string ( $op, $type, $text ) {
        my $node = Chalk::Target::LLVM::Node::_n( op => $op, type => $type, attr => { value => $text } );
        return Chalk::Target::LLVM::Piece->new( nodes => [$node], result => $node, strings => [ [ $node, $text, false ] ] );
    }
}

1;
