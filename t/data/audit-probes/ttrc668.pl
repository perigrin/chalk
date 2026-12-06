my $x = "a"; sub c { undef $x; "c" } print defined($x), c(), "\n";
