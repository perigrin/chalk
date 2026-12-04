use v5.38; my $x = 3; say "in" if 1 < $x < 5; say "out" unless 1 < $x < 3; say "eq" if 3 == $x == 1; my $y = 1 < $x <= 3; say $y;
