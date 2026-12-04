my $s = "abc"; my $r = ""; $r = chop($s) . $r while length $s; my $t = "abc"; my $u = ""; $u .= substr($t, $_, 1) for reverse 0 .. length($t) - 1; print "$r $u\n";
