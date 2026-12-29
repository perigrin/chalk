# an accessor leaves its object alone, and writes its field
use v5.44;
package P { sub new { return bless { name => 1 }, shift } sub name { $_[0]{name} = $_[1] if @_ > 1; return $_[0]{name} } }
my $p = P->new;
$p->name([]);
#: $p  Blessed[Ref[Hash]]
sub get ($o) { return $o->{name} }
my $got = get($p);
#~ $got  Int | ArrayRef | Undef
