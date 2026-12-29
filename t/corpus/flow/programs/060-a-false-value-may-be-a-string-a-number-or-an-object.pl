# a false value may be a string, a number or an object
# runs: | 1 | 2 | 3
use v5.44;
package No { use overload bool => sub { 0 } }
my $x = (undef, 0, '', bless [], 'No')[@ARGV ? $ARGV[0] : 0];
if (!$x) {
    #: $x  Undef | Str | Blessed[Ref[Array]]
}
