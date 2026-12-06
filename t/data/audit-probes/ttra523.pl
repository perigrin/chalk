my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (@$r, c()) x 2; print "@t\n";
