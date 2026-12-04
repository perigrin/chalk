my $d = {a => [1]}; my @o; push @o, $d->{a}[0], ($d->{a}[0] = 9); print join(",", map { $_ // "u" } @o), "\n";
