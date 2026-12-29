# looking at a variable through a reference does not write it
use v5.44;
use Data::Dumper;
my $x = 1;
my $kind = ref \$x;
#: $x  Int
#: $kind  Str
