my $s = "a" . "b" . "c"; my $t = $s . $s; my $u = "$s$t"; my $v = $s; $v .= $v; $v .= $v; my $w = $s x 2 eq $t ? "eq" : "ne"; print "$t $u $v $w\n";
