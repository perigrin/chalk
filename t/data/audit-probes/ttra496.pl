my $r = [1, 2]; sub c { push @$r, 9; "c" } my @t = (@$r, eval { c() }); print "@t\n";
