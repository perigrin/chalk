# a list may be repeated a number of times that is not known
# runs: | 1
use v5.44;
my $many = @ARGV;
my @row = (0) x $many;
my $x = $row[0];
#: $x  Int | Undef
my @pair = ( 1, [] ) x ( $many + 2 );
my $y = $pair[1];
#~ $y  Int | ArrayRef | Undef
my @word = qw(a b) x 2;
my $z = $word[3];
#: $z  Str
