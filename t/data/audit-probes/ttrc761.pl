my $x = "a"; sub c { $x = "z"; "c" } print join(",", map { $_ // "u" } ($x =~ /(a)/)[0], c()), "\n";
