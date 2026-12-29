# two classes that inherit one constructor
use v5.44;
package Animal { sub new { my $class = shift; my %a = (size => 1, @_); return bless { %a }, $class } }
package Dog { our @ISA = 'Animal'; sub new ($class, @rest) { return $class->SUPER::new(@rest) } sub bark { return 'woof' } }
package Cat { our @ISA = 'Animal'; sub purr { return 1 } }
my $dog = Dog->new(name => 'rex');
my $cat = Cat->new;
my $bark = $dog->bark;
my $purr = $cat->purr;
#: $bark  Str
#: $purr  Int
