# code in a pattern may write
use v5.44;
my $x = 1;
my $q = qr/a(?{ $x = [] })/;
'a' =~ $q;
#~ $x  Int | ArrayRef
