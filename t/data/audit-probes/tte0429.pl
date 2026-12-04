my $r = {a => 1}; my @o; push @o, $r->{a}, ($r->{a} = 9); print join(",", map { $_ // "u" } @o), "\n";
