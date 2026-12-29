# a function that perl always has
use v5.44;
my $n = 1;
my $s = 'abc';
eval { utf8::decode($s); $n = []; 1 };
#~ $n  ArrayRef | Int
