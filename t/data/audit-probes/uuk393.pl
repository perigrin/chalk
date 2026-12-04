my $x = "a"; my $w = 0; sub c { $w = 9; "c" } my @l = (($x =~ s/a/b/r), c()); print join(",", map { $_ // "u" } @l), "\n";
