# reading a tied variable is a call
# runs: | 1
use v5.44;
package Turns { sub TIESCALAR { bless [0] } sub FETCH { ($_[0][0]++ xor @ARGV) ? undef : 1 } }
tie my $t, 'Turns';
my $one = $t;
my $two = $t;
#: $one  Int | Undef
#: $two  Int | Undef
