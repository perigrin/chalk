my $f = "/tmp/_trp_$$.ab"; open(my $o, ">", $f) or die; print $o "a\n"; close $o; open(my $i, "<", $f) or die; my @fh = ($i); my $l = readline($fh[0]); close $fh[0]; unlink $f; print $l;
