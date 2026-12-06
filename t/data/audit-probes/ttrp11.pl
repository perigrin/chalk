my $f = "/tmp/_trp_$$.k"; open(my $o, ">", $f) or die; print $o "b\na\nc\n"; close $o; open(my $i, "<", $f) or die; chomp(my @l = <$i>); close $i; unlink $f; print join(",", sort @l), "\n";
