my $x = "a"; sub c { $x = 9; "c" } print local $_ = $x, c(), "\n";
