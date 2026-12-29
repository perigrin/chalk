# a write to a variable of perl's own may die
use v5.44;
my $x = 1;
eval { $x = []; $1 = 'a'; $x = 3 };
#~ $x  ArrayRef | Int
