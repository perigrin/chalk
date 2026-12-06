my $r = [1, 2]; sub c { $_++ for @$r; "c" } print STDOUT @$r, c(), "\n";
