my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } my @l = ($x =~ s/$p/b/r, c()); print join(",", map { $_ // "u" } @l), "\n";
