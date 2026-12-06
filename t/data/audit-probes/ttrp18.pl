my $f = "/tmp/_trp_$$.r"; open(my $o, ">", $f) or die; my $r = print $o "x"; my $c = close $o; print $r, $c, unlink($f), unlink($f), "\n";
