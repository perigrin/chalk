my $x = 1; sub c { $x = 9; "c" } eval { die $x, c(), "\n" }; print $@;
