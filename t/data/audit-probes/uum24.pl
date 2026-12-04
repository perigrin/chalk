my $x = 1; sub f { map { $_ * 2 } @_ } my @r = f($x, $x + 1); print "@r\n"; sub g { grep { $_++ } @_ } g($x); print "$x\n";
