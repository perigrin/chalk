my $x = "a"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $x =~ s/a/b/r =~ s/y/c/r), "\n";
