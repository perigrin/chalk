# a default with `//=` replaces an undef that was given
use v5.44;
sub f ($x //= []) { return $x }
my $v = f(undef);
#: $v  ArrayRef
