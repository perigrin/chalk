use v5.38; my $x = 2; my @r = map { 1 < $_ < 3 ? "y" : "n" } 1..4; say "@r";
