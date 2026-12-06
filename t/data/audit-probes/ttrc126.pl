my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $x =~ s/$p/b/r, c()), "\n";
