# a declaration at the end is no last statement
use v5.44;
sub f { []; sub inner { return 1 } }
my $got = f();
#: $got  ArrayRef
