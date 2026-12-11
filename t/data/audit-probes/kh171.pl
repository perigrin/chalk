pipe(my $r, my $w) or die; syswrite($w, "abcd"); close $w; my @a = ('p', 'q'); for my $e (@a) { sysread($r, $e, 2); print "[$e]" } print "[@a]\n";
