my $r = {}; my $n = $r + 0; my $m = 0 + $r; print $n == $r ? "same" : "diff", $n == $m ? "same" : "diff", $n > 0 ? "pos" : "zero", $r ? "t" : "f", !$r ? "t" : "f", "\n";
