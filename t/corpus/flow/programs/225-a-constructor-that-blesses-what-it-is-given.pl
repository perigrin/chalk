# a constructor that blesses what it is given
use v5.44;
package Animal { sub new { my ($class, $self) = @_; $self ||= {}; return bless $self, $class } }
package Dog { our @ISA = 'Animal'; sub bark { return 'woof' } sub kind { return 1 } }
package Cat { our @ISA = 'Animal'; sub kind { return 'cat' } }
my $d = Dog->new;
my $c = Cat->new($d);
my $kind = $d->kind;
#: $kind  Str
