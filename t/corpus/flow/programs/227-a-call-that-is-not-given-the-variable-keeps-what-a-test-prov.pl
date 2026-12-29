# a call that is not given the variable keeps what a test proved
# runs: 1
use v5.44;
package Db { sub new { return bless {}, shift } sub run { return 1 } }
sub hint ($text) { return length $text }
sub find ($n) { return $n ? Db->new : undef }
my $db = find(scalar @ARGV);
defined $db or die;
hint('ready');
#: $db  Blessed[Ref[Hash]]
$db->run;
