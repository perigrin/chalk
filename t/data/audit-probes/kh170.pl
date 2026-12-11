pipe(my $r, my $w) or die; syswrite($w, "abc"); close $w; my $b = 'v'; print "[$b]"; sysread($r, $b, 2); print "[$b]\n";
