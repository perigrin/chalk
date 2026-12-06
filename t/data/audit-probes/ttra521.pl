my $r = [1, 2]; sub c { $_++ for @$r; "c" } print join(",", reverse(@$r, c())), "\n";
