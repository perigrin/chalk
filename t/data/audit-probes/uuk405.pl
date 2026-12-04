my $x = "a"; sub c { $x = 9; "c" } my @l = (lc($x =~ s/a/B/r), c()); print join(",", map { $_ // "u" } @l), "\n";
