# a declared sub called through a variable may lend what it is given
use v5.44;
use List::Util 'first';
my $f = \&first;
my $x = 1;
$f->(sub { $_ = []; 1 }, $x);
#~ $x  Int | ArrayRef
