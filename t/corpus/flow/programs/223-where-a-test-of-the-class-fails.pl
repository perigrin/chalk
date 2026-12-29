# where a test of the class fails
# runs: | 1
use v5.44;
package Circle { sub new { return bless {}, shift } sub radius { return 1 } }
package Poly { sub new { return bless [], shift } sub points { return 3 } }
my $s;
if (@ARGV) { $s = Circle->new } else { $s = Poly->new }
if ($s isa Circle) { $s->radius }
else {
    #: $s  Blessed[Ref[Array]]
    $s->points;
}
