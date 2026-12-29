# a method called on a lookup that may find nothing
# runs: | 1
use v5.44;
package User { sub name { return 'ann' } }
sub find ($id) { return if !$id; return bless {}, 'User' }
my $user = find(scalar @ARGV);
#: $user  Undef | Blessed[Ref[Hash]]
my $name = $user->name;    # possible: Can't call method "name" on an undefined value
