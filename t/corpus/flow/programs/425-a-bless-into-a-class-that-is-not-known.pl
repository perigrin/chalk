# a bless into a class that is not known
# runs: A
use v5.44;
my $r = [];
my $q = $r;
bless $q, $ARGV[0];
#: $r  Blessed[Ref[Array]]
