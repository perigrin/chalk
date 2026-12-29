# the right side of an assignment comes first
use v5.44;
our $depth = 1;
{
    local $depth = $depth;
    #: $depth  Int
}
my @a;
my $i = 0;
$a[$i] = $i++;
#~ $a[0]  Undef | Int
