my $n = 9**9**9; my $z = $n - $n; print $z == $z ? "num" : "nan", defined($z <=> 0) ? "d" : "u", "\n";
