my $x = "a"; sub c { $x =~ /a/g; "c" } print pos($x), c(), "\n";
