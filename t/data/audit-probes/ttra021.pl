my $r = [1, 2]; sub c { $r->[1] = 9; "c" } print STDOUT @$r, c(), "\n";
