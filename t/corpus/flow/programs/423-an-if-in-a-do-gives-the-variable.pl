# an if in a do gives the variable
# runs: | 1
use v5.44;
my @c = (1);
for ( do { if (@ARGV) { $c[0] } } ) { $_ = [] }
my $got = $c[0];
#: $got  ArrayRef | Int
