# a method of a class that can be read writes only what it writes
use v5.44;
package Db { sub new { bless {}, shift } sub do ($self, $sql) { return length $sql } }
my $sql = 'select 1';
my $db = Db->new;
$db->do($sql);
#: $sql  Str
#: $db  Blessed[Ref[Hash]]
