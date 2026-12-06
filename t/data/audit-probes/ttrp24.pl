my $f = "/tmp/_trp_$$.w"; open(my $o, ">", $f) or die; print $o "1\n2\n3\n"; close $o; open(my $i, "<", $f) or die; my $s = 0; $s += $_ while <$i>; close $i; unlink $f; print "$s\n";
