# a method that one of two classes does not have
# runs: | 1
use v5.44;
package Fake { sub new { return bless {}, shift } }
package Real { sub new { return bless {}, shift } sub run { return 1 } }
my $db;
if (@ARGV) { $db = Fake->new } else { $db = Real->new }
$db->run;    # possible: Can't locate object method "run" via package "Fake"
