my $x = "a"; sub c { $x = "z"; "c" } print sprintf("%s", $x), c(), "\n";
