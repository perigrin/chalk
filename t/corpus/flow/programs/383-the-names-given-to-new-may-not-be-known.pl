# the names given to new may not be known
# runs: | size 2
use v5.44;
use experimental 'class';
class Box { field $size :param :reader = []; }
my $size = Box->new(@ARGV)->size;
#: $size  Str | ArrayRef
