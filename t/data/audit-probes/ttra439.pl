my $x = 1; sub c { $x = 9; "c" } local $, = "-"; local $\ = "\n"; print $x, c();
