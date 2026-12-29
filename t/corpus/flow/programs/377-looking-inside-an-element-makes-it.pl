# looking inside an element makes it
use v5.44;
my @a = (1);
my $v = $a[2]{k};
my ( $p, $q, $r, $end ) = ( @a, 'z' );
#: $q  Undef
#: $r  HashRef
#: $end  Str
