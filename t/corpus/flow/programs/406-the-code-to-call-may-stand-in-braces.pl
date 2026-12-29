# the code to call may stand in braces
use v5.44;
my $code = sub ($n) { return $n };
my $x = &{$code}(1);
#: $x  Int
my %by = ( one => sub { return [] } );
my $y = &{ $by{one} }(1);
#: $y  ArrayRef
