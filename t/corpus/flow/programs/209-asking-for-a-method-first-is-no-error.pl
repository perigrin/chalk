# asking for a method first is no error
# runs: | 1
use v5.44;
package Fake { sub new { return bless {}, shift } }
package Real { sub new { return bless [], shift } sub run { return 1 } }
my $db;
if (@ARGV) { $db = Fake->new } else { $db = Real->new }
if ($db->can('run')) {
    #: $db  Blessed[Ref[Array]]
    $db->run;
}
