my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } print join(",", map { $_ // "u" } $$rx =~ s/z/b/r, c()), "\n";
