# shift moves the positions
use v5.44;
sub f { my $first = shift; my ($p) = @_; return $p }
my $got = f(1, []);
#: $got  ArrayRef
