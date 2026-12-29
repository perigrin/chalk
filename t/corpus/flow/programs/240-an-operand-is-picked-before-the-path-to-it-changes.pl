# an operand is picked before the path to it changes
use v5.44;
my $node = { value => 1, next => { value => [] } };
my $list = $node;
my ($value) = ($node->{value}, $node = $node->{next});
#~ $value  Int | Undef
