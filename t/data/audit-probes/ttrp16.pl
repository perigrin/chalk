my $f = "/tmp/_trp_$$.p"; open(my $o, ">", $f) or die; print $o "a\n\nb\n\n\nc\n"; close $o; open(my $i, "<", $f) or die; { local $/ = ""; my @p = <$i>; print scalar(@p), "\n" } close $i; unlink $f;
