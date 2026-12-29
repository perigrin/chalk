# an object keeps its class where a method is wanted
use v5.44;
package Square { sub new ($class, $side) { bless [$side], $class } sub area ($self) { return $self->[0] ** 2 } }
sub area_of ($shape) { return $shape->area }
my $area = area_of(Square->new(3));
#~ $area  Num | Inf | NaN
