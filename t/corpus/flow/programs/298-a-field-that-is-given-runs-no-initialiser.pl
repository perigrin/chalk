# a field that is given runs no initialiser
use v5.44;
use experimental 'class';
my $saw = 1;
class Point { field $x :param = do { $saw = []; 1 }; }
my $p = Point->new( x => 2 );
#: $saw  Int
my $q = Point->new;
#~ $saw  Int | ArrayRef
