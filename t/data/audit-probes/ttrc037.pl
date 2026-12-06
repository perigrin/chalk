my $x = "a"; sub c { $x = 9; "c" } my @l = ($x =~ s/z/b/gr, c()); print join(",", map { $_ // "u" } @l), "\n";
