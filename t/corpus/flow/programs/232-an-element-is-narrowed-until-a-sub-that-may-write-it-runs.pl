# an element is narrowed until a sub that may write it runs
use v5.44;
package User {
    sub new { return bless { name => 'ann', hits => 0 }, shift }
    sub hit { $_[0]{hits}++; return }
    sub forget { delete $_[0]{name}; return }
}
my $u = User->new;
if (defined $u->{name}) {
    #: $u->{name}  Str
    $u->hit;
    #: $u->{name}  Str
    $u->forget;
    #~ $u->{name}  Str | Undef
}
