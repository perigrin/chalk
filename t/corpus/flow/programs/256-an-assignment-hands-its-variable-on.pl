# an assignment hands its variable on
use v5.44;
my $r = \(my $x = 1);
$$r = [];
#~ $x  Int | ArrayRef
