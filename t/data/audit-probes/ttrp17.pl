my $f = "/tmp/_trp_$$.q"; open(my $o, ">", $f) or die; print $o "a,b,c"; close $o; open(my $i, "<", $f) or die; { local $/ = ","; my @p = <$i>; chomp @p; print "@p\n" } close $i; unlink $f;
