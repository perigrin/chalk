my $r = [1, 2]; sub c { $_++ for @$r; "c" } local $, = "-"; local $\ = "\n"; print @$r, c();
