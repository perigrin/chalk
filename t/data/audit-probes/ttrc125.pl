my $x = "a"; my $p = qr/z/; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $x =~ s/$p/b/r), "\n";
