my $x = "a"; my $w = \$x; sub c { $w = \"n"; "c" } print $$w, c(), "\n";
