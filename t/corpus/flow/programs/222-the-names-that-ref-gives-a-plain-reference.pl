# the names that ref gives a plain reference
use v5.44;
my $n = 1;
my $x = \$n;
my $kind = 'none';
if (ref $x eq 'SCALAR') {
    #: $x  ScalarRef
    $kind = 'scalar';
}
my $o = bless {}, 'Dog';
if ($o isa HASH) {
    #: $o  Blessed[Ref[Hash]]
    $kind = 'hash';
}
