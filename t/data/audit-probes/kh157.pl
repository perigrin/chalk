open my $fh, '<', \"abcdef" or die; my $b = "xyz"; print "[$b]"; read($fh, $b, 2, 4); print "[", $b =~ tr/\0/./r, "]\n";
