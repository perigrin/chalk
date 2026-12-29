# an operand that is a value cannot be written
use v5.44;
my $x = 'ann';
my $clear = sub { $x = undef; return 5 };
my ($got) = ("$x", $clear->());
#: $got  Str
