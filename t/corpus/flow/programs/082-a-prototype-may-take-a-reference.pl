# a prototype may take a reference
use v5.44;
sub set :prototype(\$) { my ($r) = @_; $$r = [] }
my $x = 1;
set($x);
#~ $x  Int | ArrayRef
