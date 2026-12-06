my $x = "a"; my $w = "z"; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $x =~ s/$w/b/r, c()), "\n";
