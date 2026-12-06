my $r = [1, 2]; sub c { push @$r, 9; "c" } print join(",", reverse(@$r, c())), "\n";
