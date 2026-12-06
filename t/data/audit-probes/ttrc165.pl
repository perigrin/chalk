my $x = "a"; sub c { $x = 9; "c" } print $x // "d", c(), "\n";
