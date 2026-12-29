# an argument may be another argument
use v5.44;
sub f { $_[0] = []; my $got = $_[1]; return $got }
my $x = 1;
my $got = f( $x, $x );
#~ $got  ArrayRef | Int | Undef
