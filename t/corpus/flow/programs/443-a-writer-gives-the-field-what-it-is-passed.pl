# a writer gives the field what it is passed
use v5.44;
use experimental 'class';
class Box { field $x :reader :writer = 1; }
my $box = Box->new;
$box->set_x( [] );
my $x = $box->x;
#~ $x  Int | ArrayRef
