# filling a hash may die
use v5.44;
use Hash::Util 'lock_keys';
my %h = ( a => 1 );
lock_keys(%h);
my $x = 1;
eval { $x = []; %h = ( z => 1 ); $x = 3 };
#~ $x  ArrayRef | Int
$x = 1;
eval { $x = []; $h{b} = 2; $x = 3 };
#~ $x  ArrayRef | Int
