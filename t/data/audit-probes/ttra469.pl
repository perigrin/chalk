my $r = [1, 2]; sub c { push @$r, 9; "c" } eval { die @$r, c(), "\n" }; print $@;
