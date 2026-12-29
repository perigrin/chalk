# a variable set in a sub that is called first
use v5.44;
package Db { sub new { return bless {}, shift } sub run { return 1 } }
my $dbh;
sub connect_db { $dbh = Db->new; return }
connect_db();
my $got = $dbh->run;
#: $got  Int
