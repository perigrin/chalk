my $f = "/tmp/_trp_$$.t"; open(my $o, "+>", $f) or die; print $o "hello"; seek($o, 0, 0); my $l = <$o>; close $o; unlink $f; print "$l\n";
