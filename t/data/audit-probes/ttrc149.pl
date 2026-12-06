my $x = "a"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $x =~ tr/z/b/r), "\n";
