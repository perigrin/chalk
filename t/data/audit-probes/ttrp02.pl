my $f = "/tmp/_trp_$$.b"; open(my $o, ">", $f) or die; print $o "a\nb\nc\n"; close $o; open(my $i, "<", $f) or die; while (my $l = <$i>) { chomp $l; print "$.:$l;" } close $i; unlink $f; print "\n";
