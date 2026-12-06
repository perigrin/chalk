my $x = "a"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } lc($x) =~ s/z/b/r), "\n";
