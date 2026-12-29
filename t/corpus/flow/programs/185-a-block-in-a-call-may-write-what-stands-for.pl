# a block in a call may write what `$_` stands for
use v5.44;
use List::Util 'first';
my $x = 1;
my $found = first { $_ = []; 1 } $x;
#~ $x  Int | ArrayRef
