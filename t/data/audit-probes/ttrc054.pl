my $x = "a"; sub c { $x .= "q"; "c" } print join(",", map { $_ // "u" } ($x =~ s/z/b/r), c()), "\n";
