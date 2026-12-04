my $i = 9**9**9; print $i == $i ? "eq" : "ne", $i > 1e308 ? "gt" : "le", -$i < 0 ? "neg" : "pos", $i - $i == 0 ? "z" : "nz", defined($i <=> $i) ? "d" : "u", $i <=> 1, "\n";
