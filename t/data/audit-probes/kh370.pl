our $g = "aa"; open my $fh, '<', \"zz" or die; read($fh, $g, 2); print "[$g]"; $g =~ s/z/y/; print "[$g]\n";
