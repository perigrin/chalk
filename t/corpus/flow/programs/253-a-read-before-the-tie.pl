# a read before the tie
use v5.44;
package Gives { sub TIESCALAR { bless [] } sub FETCH { return [] } }
sub fix { tie ${ $_[0] }, 'Gives'; return }
my $x = 1;
my $before = $x;
fix(\$x);
my $after = $x;
#~ $before  Int | ArrayRef
#~ $after  Int | ArrayRef
