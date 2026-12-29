# asking for a class first is no error
# runs: | 1
use v5.44;
package Fake { sub new { return bless {}, shift } }
package Real { sub new { return bless [], shift } sub run { return 1 } }
my $db;
if (@ARGV) { $db = Fake->new } else { $db = Real->new }
if ($db isa Real) {
    #: $db  Blessed[Ref[Array]]
    $db->run;
}
$db->run if $db->isa('Real');
$db->run if ref $db eq 'Real';
my %h = (db => $db);
$h{db}->run if $h{db}->can('run');
