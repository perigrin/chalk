open(my $o, ">>", \my $buf) or die; print $o "a"; print $o "b"; close $o; open($o, ">>", \$buf); print $o "c"; close $o; print "$buf\n";
