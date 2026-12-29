# the arguments under a third name
use v5.44;
sub f { our @x; local *x = \@_; $x[0] = 1; $x[1] = []; my $g = $x[0]; return $g }
my $v;
my $got = f( $v, $v );
#~ $got  ArrayRef | Int | Undef
