# what the test of a do until matched stays, and what its block matched does not
use v5.44;
my @lines = ( 'x', 'n=5' );
my $line;
do { $line = shift @lines } until $line =~ /n=(\d)/;
#: $1  Str
'zz' =~ /z/ or die;
do { 'ab' =~ /(a)/ } until 1;
#~ $1  Str | Undef
