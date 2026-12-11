open my $fh, '<', \"a\nb\n" or die; while (<$fh>) { chomp; print "[$_]" } print "\n";
