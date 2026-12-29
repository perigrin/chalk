# a constructor given a name it does not know
use v5.44;
use experimental 'class';
class Point { field $x :param = 0; }
Point->new(y => 1);    # certain: Unrecognized parameters for "Point" constructor
