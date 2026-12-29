# code after die is never reached
use v5.44;
my $x = 1;
eval {
    die "out\n";
    #: $x  None
};
#: $x  Int
