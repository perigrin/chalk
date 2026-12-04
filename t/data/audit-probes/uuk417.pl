my $x = "a"; sub c { $x = 9; "c" } my @l = (("q" =~ s/q/b/r), c()); print join(",", map { $_ // "u" } @l), "\n";
