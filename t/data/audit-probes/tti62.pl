my $i = 0; my @c = map { my $n = $_; sub { $n + $i++ } } 1..3; print join(",", map { $_->() } @c), " $i\n";
