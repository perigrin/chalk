use v5.38; my $n = 0; sub t { $n++; $_[0] } say t(1) < t(2) < t(3) ? "y" : "n", $n; $n = 0; say t(3) < t(2) < t(1) ? "y" : "n", $n;
