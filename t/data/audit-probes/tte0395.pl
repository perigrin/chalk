my $r = [1, 2]; my @o; push @o, @$r, ($r->[1] = 9); print join(",", map { $_ // "u" } @o), "\n";
