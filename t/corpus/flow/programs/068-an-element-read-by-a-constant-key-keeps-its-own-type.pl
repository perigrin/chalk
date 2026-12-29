# an element read by a constant key keeps its own type
use v5.44;
my %h = (id => 1, tags => []);
my $id = $h{id};
#~ $id  Int | Undef
