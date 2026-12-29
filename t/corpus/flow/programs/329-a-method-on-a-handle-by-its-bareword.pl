# a method on a handle by its bareword
use v5.44;
my $n = 1;
eval { STDERR->autoflush(1); $n = []; 1 };
#~ $n  ArrayRef | Int
