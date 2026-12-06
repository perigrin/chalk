my $f = "/tmp/_trp_$$.ad"; { open(my $o, ">", $f) or die; print $o "scoped\n"; } open(my $i, "<", $f) or die; print <$i>; close $i; unlink $f;
