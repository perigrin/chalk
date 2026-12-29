# a write that is followed by a die in a sub
use v5.44;
my $x = 1;
my $f = sub { $x = []; die "out\n" };
eval { $f->() };
#~ $x  Int | ArrayRef
