# a tied hash gives what FETCH gives
use v5.44;
package Store {
    sub TIEHASH { return bless {}, shift }
    sub FETCH { my ( $self, $key ) = @_; return $self->{$key} }
    sub STORE { my ( $self, $key, $value ) = @_; $self->{$key} = [$value]; return }
}
tie my %h, 'Store';
$h{a} = 1;
my $x = $h{a};
#~ $x  Int | ArrayRef | Undef
