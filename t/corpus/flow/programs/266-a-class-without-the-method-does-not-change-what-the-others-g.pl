# a class without the method does not change what the others give
# runs: | 1
use v5.44;
package Fake { sub new { return bless {}, shift } }
package Real { sub new { return bless {}, shift } sub run { return 1 } }
my $db = @ARGV ? Real->new : Fake->new;
my $got = eval { $db->run };
#: $got  Int | Undef
#: $db  Blessed[Ref[Hash]]
