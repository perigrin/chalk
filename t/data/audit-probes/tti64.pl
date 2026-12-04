my @c; my $k = 0; while ($k < 3) { my $v = $k; push @c, sub { $v . $k }; $k++ } print join(",", map { $_->() } @c), "\n";
