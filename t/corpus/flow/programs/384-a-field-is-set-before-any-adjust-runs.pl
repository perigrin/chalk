# a field is set before any ADJUST runs
use v5.44;
use experimental 'class';
class Box {
    my $seen;
    field $empty;
    ADJUST { $seen = $self->size }
    field $size :param;
    method size  { return $size }
    method seen  { return $seen }
    method empty { return $empty }
}
my $box = Box->new( size => 1 );
my $seen = $box->seen;
#~ $seen  Int | Undef
my $size = $box->size;
#: $size  Int
my $empty = $box->empty;
#: $empty  Undef
