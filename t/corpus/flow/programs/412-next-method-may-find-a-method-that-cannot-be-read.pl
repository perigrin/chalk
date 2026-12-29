# next::method may find a method that cannot be read
# runs: int | undef | array | glob
use v5.44;
package Kid {
    use mro 'c3';
    use parent 'Unseen';
    sub new { return bless {}, shift }
    sub value { my $self = shift; return $self->next::method }
}
my $x = Kid->new->value;
#: $x  Scalar
