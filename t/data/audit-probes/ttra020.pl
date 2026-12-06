my $r = [1, 2]; sub c { $r->[1] = 9; "c" } eval { die @$r, c(), "\n" }; print $@;
