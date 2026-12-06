my @x = ("a"); sub c { $x[0] = 9; "c" } print join(",", map { c(); $_ // "u" } $x[0] =~ s/z/b/r), "\n";
