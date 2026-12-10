sub bump { $_++ for @_ } my ($p, @q) = (1, 2, 3); bump($p, @q); print "$p @q\n";
