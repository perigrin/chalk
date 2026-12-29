# the code in a format may write
use v5.44;
my $x = 1;
format STDOUT =
@<<<
do { $x = []; 'a' }
.
write;
#~ $x  Int | ArrayRef
