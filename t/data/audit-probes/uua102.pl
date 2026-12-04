my $s = "abc"; my @r = map { index($s, $_) >= 0 ? "y" : "n" } qw(a z c); print "@r\n"; my $k = (index($s, "z") == -1) + 5; print "$k\n";
