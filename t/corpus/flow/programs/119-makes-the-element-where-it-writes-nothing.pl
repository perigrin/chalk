# &&= makes the element where it writes nothing
use v5.44;
my %h;
$h{k} &&= 1;
my ($v) = values %h;
#: $v  Undef
