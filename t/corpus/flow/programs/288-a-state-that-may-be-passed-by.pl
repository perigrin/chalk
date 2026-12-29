# a state that may be passed by
# runs: | 1
use v5.44;
my $c = @ARGV;
sub f { state $v = 1 if $c; return $v }
my $got = f();
#: $got  Undef | Int
