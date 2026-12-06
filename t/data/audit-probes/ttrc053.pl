my $x = "a"; sub c { $x .= "q"; "c" } print join(",", map { c(); $_ // "u" } ($x =~ s/z/b/r)), "\n";
