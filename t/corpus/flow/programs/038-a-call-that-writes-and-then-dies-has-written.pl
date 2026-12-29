# a call that writes and then dies has written
use v5.44;
my $x = 1;
sub f { $x = []; die "out\n" }
eval { f() };
#~ $x  Int | ArrayRef
