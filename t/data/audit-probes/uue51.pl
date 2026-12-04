my %h = (a=>1,b=>2); my ($x, $y) = @h{qw(a b)}; my %g = (%h, c=>3, a=>9); print "$x$y", join(",", map {"$_$g{$_}"} sort keys %g), "\n";
