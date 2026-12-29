# a reference to a part of a string writes the string
use v5.44;
my $x = 5;
my $part = \substr($x, 0, 1);
$$part = 'zz';
#: $x  Str
