use v5.38; my $n = 0; sub t { $n++; $_[0] } say t(1) < t(5) < t(3) ? "y" : "n", $n; $n = 0; say t(5) < t(1) < t(3) ? "y" : "n", $n;
