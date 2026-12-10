our %H = (a => 1); sub g { local @H{qw(a b)} = (5, 6); join ',', map { "$_=$H{$_}" } sort keys %H } print g(), ' ', join(',', sort keys %H), "\n";
