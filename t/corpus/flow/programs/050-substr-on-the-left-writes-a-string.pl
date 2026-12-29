# substr on the left writes a string
use v5.44;
my $x = 12;
substr($x, 0, 1) = 'z';
#: $x  Str
