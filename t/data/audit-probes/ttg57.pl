my $n = 255; my $s = ""; while ($n > 0) { $s = ($n % 2) . $s; $n = int($n / 2) } print "$s ", oct("0b$s"), " ", sprintf("%b", 255), "\n";
