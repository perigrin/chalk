# SUPER:: finds the AUTOLOAD of a class above
use v5.44;
package Base { sub AUTOLOAD { return 7 } sub DESTROY { } }
package Kid {
    use parent -norequire, 'Base';
    sub new { return bless {}, shift }
    sub m { my $self = shift; return $self->SUPER::m }
}
my $x = Kid->new->m;
#: $x  Int
