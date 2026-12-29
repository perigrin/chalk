# `[...]` keeps a type to each position
use v5.44;
my $r = [ 1, undef ];
my ( $n, $u ) = @$r;
#: $n  Int
#: $u  Undef
#: $r->[0]  Int
push @$r, [];
my $last = pop @$r;
#: $last  ArrayRef
