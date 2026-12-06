my $r = [1, 2]; sub c { $r->[1] = 9; "c" } local $, = "-"; local $\ = "\n"; print @$r, c();
