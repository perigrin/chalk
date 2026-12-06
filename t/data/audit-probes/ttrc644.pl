my $x = "a\n"; sub c { $x = 9; "c" } print chomp($x), c(), "\n";
