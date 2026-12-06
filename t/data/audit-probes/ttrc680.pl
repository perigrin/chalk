my $x = "a"; sub c { $x = "zzz"; "c" } print length($x), c(), "\n";
