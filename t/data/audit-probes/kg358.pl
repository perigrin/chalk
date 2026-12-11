sub g { my $x = 9; my $s = sprintf("abc%n", $x); return $x } print g(), "\n";
