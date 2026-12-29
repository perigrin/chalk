# a hash that is spread into another keeps the keys after it
use v5.44;
my %d = ( size => 1 );
my %h = ( %d, n => 3, list => [], u => undef );
my $n = $h{n};
#~ $n  Int | Undef
