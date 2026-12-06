my $f = "/tmp/_trp_$$.o"; open(FH, ">", $f) or die; print FH "bare\n"; close(FH); open(FH, "<", $f) or die; my $l = <FH>; close FH; unlink $f; print $l;
