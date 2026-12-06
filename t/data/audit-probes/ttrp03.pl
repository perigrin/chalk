my $f = "/tmp/_trp_$$.c"; open(my $o, ">", $f) or die; print $o "x"; close $o; open($o, ">>", $f) or die; print $o "y\n"; close $o; open(my $i, "<", $f) or die; print <$i>; close $i; unlink $f;
