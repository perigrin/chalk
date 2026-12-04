my $s = ""; for my $i (1..5) { $s .= $i; $s .= "," unless $i == 5 } my $t = ""; $t = "$t$_" for qw(a b c); my $u = ""; $u = $_ . $u for qw(a b c); print "$s $t $u\n";
