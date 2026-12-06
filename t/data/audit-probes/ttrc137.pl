my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $x =~ s/$w/b/r), "\n";
