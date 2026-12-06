my $r = [1, 2]; sub c { $_++ for @$r; "c" } printf("%s-%s-%s\n", @$r, c(), "z");
