# the first turn of do while is not tested
use v5.44;
my $x;
do {
    #: $x  Undef
} while (defined $x);
