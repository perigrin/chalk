# a glob can be called
use v5.44;
sub f { [] }
my $g = *f;
my $v = $g->();
#: $v  ArrayRef
