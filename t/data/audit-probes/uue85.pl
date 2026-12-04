my $s = "hello world"; (my $t = $s) =~ s/o/0/g; my $n = ($s =~ s/l/L/g); my $u = $s =~ s/(\w+)/\u$1/gr; my $v = $s =~ s/(\w+) (\w+)/$2 $1/r; my $w = $s =~ s/x/y/; print "$t|$n|$s|$u|$v|[$w]\n";
