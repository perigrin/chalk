my $f = "/tmp/_trp_$$.ac"; open(my $o, ">", $f) or die; my %h = (out => $o); print { $h{out} } "via hash\n"; close $h{out}; open(my $i, "<", $f) or die; print <$i>; close $i; unlink $f;
