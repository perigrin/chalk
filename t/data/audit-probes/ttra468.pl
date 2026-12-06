my $r = [1, 2]; sub c { push @$r, 9; "c" } printf("%s-%s-%s\n", @$r, c(), "z");
