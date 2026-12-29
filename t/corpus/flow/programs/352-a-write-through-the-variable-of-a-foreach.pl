# a write through the variable of a foreach
use v5.44;
my @v = ( 1, 2 );
$_ = 'abc' for @v;
my ($first) = @v;
#: $first  Str
