my $x = "ab"; my @o; push @o, $x, ($x =~ s/a/Q/); print join(",", map { $_ // "u" } @o), "\n";
