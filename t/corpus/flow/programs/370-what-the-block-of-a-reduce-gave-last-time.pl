# what the block of a reduce gave last time
use v5.44;
use List::Util 'reduce';
my $got = reduce { ref $a ? 'x' : [ $a, $b ] } 1, 2, 3;
#~ $got  ArrayRef | Str
