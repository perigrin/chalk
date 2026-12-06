our $x = "a"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $x =~ s/z/b/r, c()), "\n";
