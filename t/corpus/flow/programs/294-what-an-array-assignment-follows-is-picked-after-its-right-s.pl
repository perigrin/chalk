# what an array assignment follows is picked after its right side
use v5.44;
my $old = [1];
my $r   = $old;
@$r = do { $r = []; ('abc') };
#: $old->[0]  Int
#: $r->[0]  Str
