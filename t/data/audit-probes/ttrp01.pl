my $f = "/tmp/_trp_$$.a"; open(my $o, ">", $f) or die; print $o "a\nb\n"; close $o; open(my $i, "<", $f) or die; my @l = <$i>; close $i; unlink $f; print scalar(@l), $l[1];
