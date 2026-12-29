# a my that a BEGIN has written
use v5.44;
my $x;
BEGIN { $x = [] }
#~ $x  Undef | ArrayRef
