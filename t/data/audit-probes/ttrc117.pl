my $x = "a"; my $rx = \$x; sub c { $x = 9; "c" } print $$rx =~ s/z/b/r, c(), "\n";
