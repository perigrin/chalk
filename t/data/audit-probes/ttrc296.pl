my $x = "a"; sub c { $x = 9; "c" } print (my $cp = $x), c(), "\n";
