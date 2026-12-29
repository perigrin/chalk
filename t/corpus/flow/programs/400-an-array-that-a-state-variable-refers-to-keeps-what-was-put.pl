# an array that a state variable refers to keeps what was put there
use v5.44;
sub f { state $r = [1]; my ($g) = @$r; $r->[0] = []; return $g }
my $first = f();
my $got   = f();
#~ $got  ArrayRef | Int | Undef
