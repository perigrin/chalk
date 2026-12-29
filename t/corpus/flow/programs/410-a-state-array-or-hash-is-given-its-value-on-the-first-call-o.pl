# a state array or hash is given its value on the first call only
use v5.44;
sub f { my $x = 1; state @s = ( $x = [] ); return $x }
my $first = f();
#~ $first  Int | ArrayRef
my $second = f();
#~ $second  Int | ArrayRef
sub g { my $x = 1; state %s = ( a => $x = [] ); return $x }
g();
my $again = g();
#~ $again  Int | ArrayRef
sub h { state %seen; my $had = $seen{a}; $seen{a} = []; return $had }
h();
my $had = h();
#~ $had  ArrayRef | Undef
