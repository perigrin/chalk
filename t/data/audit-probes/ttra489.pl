my $r = [1, 2]; sub c { push @$r, 9; "c" } local $, = "-"; local $\ = "\n"; print @$r, c();
