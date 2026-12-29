# undef compared as a number
use v5.44;
my $x = 0;
my $same = $x == undef;    # certain: Use of uninitialized value in numeric eq
