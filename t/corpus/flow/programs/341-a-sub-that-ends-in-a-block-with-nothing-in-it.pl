# a sub that ends in a block with nothing in it
use v5.44;
sub f { my $r = []; my $s = $r; { ; } }
my $got = f();
#: $got  Undef
