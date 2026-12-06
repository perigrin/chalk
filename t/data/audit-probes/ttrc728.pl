my $x = "a"; sub c { $x = "z"; "c" } print reverse($x), c(), "\n";
