my $r = [1, 2]; sub c { $r->[1] = 9; "c" } printf("%s-%s-%s\n", @$r, c(), "z");
