my $s = "abc"; my $n = ($s .= "d") =~ tr/a-z//; my $l = length($s .= "e"); (my $t = $s) .= "!"; my $u = ($s x= 2); print "$s|$n|$l|$t|$u\n";
