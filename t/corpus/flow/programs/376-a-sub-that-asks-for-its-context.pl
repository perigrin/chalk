# a sub that asks for its context
use v5.44;
sub names { my @r = ( [] ); return wantarray ? 'abc' : \@r }
my $x = names();
#: $x  ArrayRef
my ($y) = names();
#: $y  Str
sub early { if (wantarray) { return 1 } return [] }
my $z = early();
#: $z  ArrayRef
