# an argument is written after a shift
use v5.44;
sub f { my $i = shift; $_[$i] = []; my $got = $_[0]; return $got }
my $x = 1;
my $got = f( 1, $x, $x );
#~ $got  ArrayRef | Int | Undef
