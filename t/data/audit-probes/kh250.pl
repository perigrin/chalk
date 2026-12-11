open my $fh, '<', \"a\nb\n" or die; my @l = <$fh>; chomp @l; print "[@l]", eof($fh) ? 1 : 0, "\n";
