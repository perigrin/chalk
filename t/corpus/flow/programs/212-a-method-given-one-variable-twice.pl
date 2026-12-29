# a method given one variable twice
use v5.44;
package Two { sub swap { $_[1] = []; my $seen = $_[2]; return $seen } }
my $x = 1;
my $got = Two->swap($x, $x);
#~ $got  Undef | Str | ArrayRef
