# a string eval may write any variable in its sight
# runs: int | array
use v5.44;
my $x = 1;
my %code = (int => '$x = 2', array => '$x = []');
eval $code{$ARGV[0]};
#: $x  Scalar
