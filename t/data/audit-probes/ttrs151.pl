my $x = 1; sub c { $x = 9; "c" } printf STDOUT "%s-%s\n", $x, c();
