my $s = "racecar"; my $p = $s eq reverse($s) ? "pal" : "not"; my $t = "hello"; my $q = $t eq reverse($t) ? "pal" : "not"; my $r = lc("A man a plan") =~ tr/a-z//cdr; print "$p $q $r\n";
