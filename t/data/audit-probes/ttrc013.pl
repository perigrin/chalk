my $x = "a"; sub c { $x = 9; "c" } my @l = ($x =~ s/z/b/r =~ s/y/c/r, c()); print join(",", map { $_ // "u" } @l), "\n";
