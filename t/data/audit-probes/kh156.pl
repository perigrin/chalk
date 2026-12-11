open my $fh, '<', \"abcdef" or die; my $b = "x"; print "[$b]"; my $n = read($fh, $b, 2); print "[$n$b]\n";
