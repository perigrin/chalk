my $r = [1, 2]; sub c { $_++ for @$r; "c" } eval { die @$r, c(), "\n" }; print $@;
