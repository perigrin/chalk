# goto &f gives what f gives
use v5.44;
sub f { return [] }
sub g { goto &f }
my $v = g();
#: $v  ArrayRef
