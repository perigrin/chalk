# a signature does not stop a sub from writing its arguments
use v5.44;
no warnings 'experimental::args_array_with_signatures';
sub f ($p) { $_[0] = [] }
my $x = 1;
f($x);
#~ $x  Int | ArrayRef
