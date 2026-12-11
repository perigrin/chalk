open my $fh, '<', \"a\nb\n" or die; my $l = <$fh>; { local $/; my $rest = <$fh>; print "[$rest]" } print length($l), "\n";
