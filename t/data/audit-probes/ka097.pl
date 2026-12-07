my @s; for my $i (1 .. 3) { push @s, sub { $i * 10 } } print join(",", map { $_->() } @s), "\n";
