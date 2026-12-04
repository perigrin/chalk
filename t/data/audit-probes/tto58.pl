sub f1 { 1 } my $r = \&f1; my $s = \&{"f1"}; my $t = *f1{CODE}; print $r == $s ? "same" : "diff", $r == $t ? "same" : "diff", "\n";
