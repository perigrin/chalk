my $x = 1; sub c { $x = 9; "c" } printf("%s-%s-%s\n", $x, c(), "z");
