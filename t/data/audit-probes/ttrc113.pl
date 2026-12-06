my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } print join(",", map { c(); $_ // "u" } $$rx =~ s/z/b/r), "\n";
