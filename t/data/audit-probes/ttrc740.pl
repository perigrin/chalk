my $x = "a b"; sub c { $x = "z"; "c" } print split(/ /, $x), c(), "\n";
