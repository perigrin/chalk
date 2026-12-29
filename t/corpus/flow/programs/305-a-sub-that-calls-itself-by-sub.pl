# a sub that calls itself by __SUB__
use v5.44;
my $down = sub ($n) { return $n < 1 ? [] : __SUB__->( $n - 1 ) };
my $got = $down->(2);
#: $got  ArrayRef
