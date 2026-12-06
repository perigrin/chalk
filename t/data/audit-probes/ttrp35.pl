my $f = "/tmp/_trp_$$.ah"; open(my $o, ">", $f) or die; print $o "x y\n"; close $o; open(my $i, "<", $f) or die; my ($p, $q) = split " ", <$i>; close $i; unlink $f; print "$q$p\n";
