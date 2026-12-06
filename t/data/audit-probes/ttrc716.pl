my $x = "a"; sub c { $x = "z"; "c" } print join("", $x), c(), "\n";
