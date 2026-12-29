# a call through a variable may write what it is given
use v5.44;
my $x = 1;
my $change = sub { $_[0] = [] };
#: $x  Int
$change->($x);
#~ $x  Int | ArrayRef
