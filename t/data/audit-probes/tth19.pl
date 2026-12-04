my $s = "hello world"; (my $t = $s) =~ tr/a-zA-Z//cd; (my $u = $s) =~ tr/a-z/*/c; (my $v = $s) =~ y/lo/01/; my $n = ($s =~ tr/a-z//c); print "$t|$u|$v|$n\n";
