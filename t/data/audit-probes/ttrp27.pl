my $f = "/tmp/_trp_$$.z"; open(my $o, ">", $f) or die; print $o "x"; close $o; my @st = stat($f); print scalar(@st), $st[7], "\n"; unlink $f;
