my $x = "a"; sub c { $x = "zz"; "c" } print substr($x, 0), c(), "\n";
