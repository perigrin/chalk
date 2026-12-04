use v5.38; my $x = 5; my @r = (1 < $x < 10, 10 < $x < 20); say scalar(@r), $r[0], "[$r[1]]";
