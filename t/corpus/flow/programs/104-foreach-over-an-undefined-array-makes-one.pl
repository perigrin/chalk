# foreach over an undefined array makes one
use v5.44;
my $x;
for my $e (@$x) { }
#~ $x  ArrayRef | Undef
