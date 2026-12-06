my $r = [1, 2]; sub c { push @$r, 9; "c" } print STDOUT @$r, c(), "\n";
