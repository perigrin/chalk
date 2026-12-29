# a hash read as an array
use v5.44;
my $r = { a => 1 };
my $first = $r->[0];    # certain: Not an ARRAY reference
