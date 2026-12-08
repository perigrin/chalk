my @s; for (1 .. 3) { my $j = $_; push @s, sub { $j * 10 } } print join(',', map { $_->() } @s), "\n";
