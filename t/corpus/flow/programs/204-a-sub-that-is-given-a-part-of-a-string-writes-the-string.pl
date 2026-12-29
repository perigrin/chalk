# a sub that is given a part of a string writes the string
use v5.44;
sub w { $_[0] = 'ab' }
my $y = 5;
w(substr($y, 0, 1));
#: $y  Str
