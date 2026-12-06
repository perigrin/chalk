my $x = "a"; sub c { $x = 9; "c" } print ref(\$x), c(), "\n";
