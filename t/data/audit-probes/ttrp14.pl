my $f = "/tmp/_trp_$$.n"; open(my $o, ">", $f) or die; print $o "x\n" for 1 .. 5; close $o; open(my $i, "<", $f) or die; 1 while <$i>; print $., "\n"; close $i; unlink $f;
