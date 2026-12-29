# a file that is run reaches package variables only
use v5.44;
our $x = 1;
my $y = 1;
my $given = do './there-is-no-such-file.pl';
#: $x  Scalar
#: $y  Int
#: $given  Scalar
