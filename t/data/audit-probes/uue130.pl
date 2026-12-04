my $i = 0; my @o; until ($i >= 3) { push @o, $i++ } push @o, "w" while @o < 5; pop @o until @o < 4; unless (@o > 5) { push @o, "u" } else { push @o, "e" } print "@o\n";
