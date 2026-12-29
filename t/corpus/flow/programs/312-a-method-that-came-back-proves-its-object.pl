# a method that came back proves its object
# runs: | 1
use v5.44;
package Db { sub new { return bless {}, shift } sub run { return 1 } }
package main;
my $db = @ARGV ? Db->new : undef;
eval {
    $db->run;
    #: $db  Blessed[Ref[Hash]]
    1;
};
#: $db  Blessed[Ref[Hash]] | Undef
