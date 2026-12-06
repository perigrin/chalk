my @x = ("a"); sub c { $x[0] = 9; "c" } print join(",", map { $_ // "u" } $x[0] =~ s/z/b/r, c()), "\n";
