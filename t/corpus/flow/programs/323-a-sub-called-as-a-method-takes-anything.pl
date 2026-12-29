# a sub called as a method takes anything
# runs: | 1
use v5.44;
my $m = sub { return 1 };
my $x = @ARGV ? [] : undef;
my $got = $x->$m;
#: $got  Int
#: $x  Undef | ArrayRef
