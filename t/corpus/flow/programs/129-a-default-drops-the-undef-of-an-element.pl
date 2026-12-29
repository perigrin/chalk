# a default drops the undef of an element
# runs: | 1
use v5.44;
my %h = (id => @ARGV ? undef : []);
my $v = $h{id} // 0;
#: $v  ArrayRef | Int
