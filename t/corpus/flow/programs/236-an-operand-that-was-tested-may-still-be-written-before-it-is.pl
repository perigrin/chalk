# an operand that was tested may still be written before it is read
use v5.44;
my $x = 1;
my $clear = sub { $x = undef; return 5 };
my ($got) = ((defined $x ? $x : 0), $clear->());
#~ $got  Int | Undef
$x = 1;
my ($other) = (($x // 0), $clear->());
#~ $other  Int | Undef
