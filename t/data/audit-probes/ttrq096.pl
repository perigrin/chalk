my @subs; my $i = 0; while ($i < 3) { my $j = $i; push @subs, sub { $j }; $i++ } print join(",", map { $_->() } @subs), "\n";
