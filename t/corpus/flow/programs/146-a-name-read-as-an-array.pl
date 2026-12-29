# a name read as an array
use v5.44;
my $r = 'names';
my @all = @$r;    # certain: Can't use string ("names") as an ARRAY ref
