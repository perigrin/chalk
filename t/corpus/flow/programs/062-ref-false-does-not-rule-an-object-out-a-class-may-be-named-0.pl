# ref false does not rule an object out: a class may be named 0
# runs: | 1
use v5.44;
my $x = @ARGV ? 1 : bless [], '0';
if (!ref $x) {
    #: $x  Int | Blessed[Ref[Array]]
}
