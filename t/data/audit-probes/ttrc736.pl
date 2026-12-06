my $x = "a b"; sub c { $x = "z"; "c" } print join(",", map { c(); $_ // "u" } split(/ /, $x)), "\n";
