my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (@$r, "" . c()); print "@t\n";
