use v5.42; sub path ($to) { "<$to>" } my %g = (B => 2, A => 1); for my $v (sort keys %g) { printf "%s %s\n", $v, path($v) }
