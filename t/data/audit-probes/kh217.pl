open my $fh, '<', \"a;b;c" or die; for my $sep (';', ';') { local $/ = $sep; my $l = <$fh>; print "[$l]" } print "\n";
