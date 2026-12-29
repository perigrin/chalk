# a test still narrows a variable that methods are called on
use v5.44;
package Row { sub new { return bless {}, shift } sub name { return 'ann' } }
package Rows { sub new { return bless { left => 2 }, shift } sub next ($self) { return $self->{left}-- > 0 ? Row->new : undef } }
my $rows = Rows->new;
while (my $row = $rows->next) {
    #: $row  Blessed[Ref[Hash]]
    $row->name;
    #: $row  Blessed[Ref[Hash]]
}
