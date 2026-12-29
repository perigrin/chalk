# a closure over a foreach variable
use v5.44;
my @c;
for my $y ([]) { push @c, sub { return $y } }
my $got = $c[0]->();
#: $got  ArrayRef
