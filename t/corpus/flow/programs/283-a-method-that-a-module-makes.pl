# a method that a module makes
use v5.44;
package Point { use Class::Struct; struct(x => '$') }
my $p = Point->new(x => []);
#: $p  Scalar
my $after = 1;
#: $after  Int
