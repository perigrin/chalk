# a constant sub is its constant
use v5.44;
use constant DAY => 60 * 60 * 24;
use constant { NAME => 0, DEBUG => 0 };
my $two = DAY * 2;
#: $two  Int
my @self = ('ann', 1);
$self[NAME] = [];
#: $self[0]  ArrayRef
my $x = 1;
$x = [] if DEBUG;
#: $x  Int
