use v5.38; my $n = 0; sub t { $n++; 3 } say "in" if 1 < t() < 5; say $n; say "c" if 1 <= 2 <= 2 <= 3; say "d" unless 3 > 2 > 2;
