# bless is seen by every reference
use v5.44;
my $r = [];
my $q = $r;
bless $q, '0';
if (!ref $r) {
    #: $r  Blessed[Ref[Array]]
}
