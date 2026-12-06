sub mm { my @r = (3, 1, 2); return (sort { $a <=> $b } @r)[0, -1] } my ($mn, $mx) = mm(); print "$mn$mx\n";
