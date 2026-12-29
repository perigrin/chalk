# an ampersand call passes @_ on
use v5.44;
sub set { $_[0] = [] }
sub g { my ($p) = @_; &set; return $p }
my $x = 1;
g($x);
#~ $x  Int | ArrayRef
