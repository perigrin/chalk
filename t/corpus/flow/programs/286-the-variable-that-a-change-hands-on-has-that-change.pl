# the variable that a change hands on has that change
# runs: | 1
use v5.44;
my $c = @ARGV;
my $i;
my ($got) = (++$i, ($c ? ($i = undef) : 0));
#~ $got  Undef | Int | Inf
