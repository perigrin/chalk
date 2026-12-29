# a method may keep the variable and write it later
use v5.44;
package Keeps { my $kept; sub new { return bless {}, shift } sub keep { $kept = \$_[1]; return } sub later { $$kept = []; return } }
my $k = Keeps->new;
my $x = 1;
#: $x  Int
$k->keep($x);
$x = 5;
$k->later;
#~ $x  Int | ArrayRef
