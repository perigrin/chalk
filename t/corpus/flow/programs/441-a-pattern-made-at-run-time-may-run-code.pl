# a pattern made at run time may run code
use v5.44;
use re 'eval';
my $x    = 1;
my $code = '(?{ $x = [] })';
my $ok   = 'a' =~ /$code/;
#: $x  Scalar
