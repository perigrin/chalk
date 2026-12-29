# an object made on both arms is one or the other
# runs: | 1
use v5.44;
package Fake { sub new { return bless {}, shift } sub run { return 1 } }
package Real { sub new { return bless [], shift } sub run { return 'ok' } }
my $db;
if (@ARGV) { $db = Fake->new } else { $db = Real->new }
#: $db  Blessed[Ref[Hash]] | Blessed[Ref[Array]]
my $got = $db->run;
#: $db  Blessed[Ref[Hash]] | Blessed[Ref[Array]]
#: $got  Str
