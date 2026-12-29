# defined removes undef, and only undef
# runs: | 1
use v5.44;
my $x = @ARGV ? 1 : undef;
if (defined $x) {
    #: $x  Int
} else {
    #: $x  Undef
}
