my $r = [1]; my $s = $r; my $t = [1]; print $r == $s ? "same" : "diff", $r == $t ? "same" : "diff", "$r" eq "$s" ? "same" : "diff", "$r" eq "$t" ? "same" : "diff", $r eq $s ? "same" : "diff", "\n";
