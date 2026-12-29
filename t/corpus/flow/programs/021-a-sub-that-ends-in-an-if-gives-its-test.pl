# a sub that ends in an if gives its test
use v5.44;
sub f ($c) { if ($c) { [] } }
my ($no, $yes) = (scalar(f('')), scalar(f(1)));
#~ $no  Str | ArrayRef
#~ $yes  Str | ArrayRef
