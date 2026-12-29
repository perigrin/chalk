# a sub that uses @_ in the middle has no positions
use v5.44;
sub f { my $n = @_; my $p = shift; return $p }
my $got = f(1, []);
#~ $got  Int | ArrayRef | Undef
