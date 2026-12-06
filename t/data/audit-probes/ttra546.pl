my $r = [1, 2]; sub c { $_++ for @$r; "c" } my @t = (@$r, eval { c() }); print "@t\n";
