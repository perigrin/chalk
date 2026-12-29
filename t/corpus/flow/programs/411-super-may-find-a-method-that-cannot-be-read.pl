# SUPER:: may find a method that cannot be read
# runs: int | undef | array | glob
use v5.44;
use Unseen;
package Kid {
    our @ISA = 'Unseen';
    sub new { return bless {}, shift }
    sub value { my $self = shift; return $self->SUPER::value }
}
my $x = Kid->new->value;
#: $x  Scalar
