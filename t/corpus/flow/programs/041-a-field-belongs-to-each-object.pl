# a field belongs to each object
use v5.44;
use experimental 'class';
class Pair {
    field $x = 1;
    method get { return $x }
    method ask ($other) { $x = []; return $other->get }
}
my $got = Pair->new->ask(Pair->new);
#~ $got  Int | ArrayRef
