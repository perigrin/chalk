# a default does not drop the undef of a tied variable
use v5.44;
package Once { sub TIESCALAR { bless [0] } sub FETCH { $_[0][0]++ ? undef : 1 } }
tie my $t, 'Once';
my $v = $t // 5;
#~ $v  Int | Undef
