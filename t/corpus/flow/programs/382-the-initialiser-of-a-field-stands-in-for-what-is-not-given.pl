# the initialiser of a field stands in for what is not given
use v5.44;
use experimental 'class';
class Box {
    field $a :param(a) :reader = [];
    field $b :param(b) //= [];
    field $c :param(c) ||= [];
    method b { return $b }
    method c { return $c }
}
my $box = Box->new( a => undef, b => undef, c => 0 );
my $a1 = $box->a;
#: $a1  Undef
my $b1 = $box->b;
#: $b1  ArrayRef
my $c1 = $box->c;
#~ $c1  Int | ArrayRef
