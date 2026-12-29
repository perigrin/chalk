# a field may be written by new and read by a method
# runs: | 1
use v5.44;
use experimental 'class';
class Point { field $x :param :reader }
my $got = Point->new(x => @ARGV ? [] : 1)->x;
#: $got  Int | ArrayRef
