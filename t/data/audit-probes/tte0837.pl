my $x = 1; my $cf = sub { $x }; my @o; push @o, $cf->(), ($x = 9); print join(",", map { $_ // "u" } @o), "\n";
