my $a = sub { 1 }; my $b = $a; my $c = sub { 1 }; print $a == $b ? "same" : "diff", $a == $c ? "same" : "diff", $a != $c ? "ne" : "eq", "\n";
