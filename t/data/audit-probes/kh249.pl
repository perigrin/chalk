open my $fh, '<', \"a\nb\n" or die; chomp(my $l = <$fh>); print "[$l]"; my $m = <$fh>; print length($m), "\n";
