open my $fh, '<', \"abcde" or die; { local $/ = \2; my @r = <$fh>; print "[@r]" } print "\n";
