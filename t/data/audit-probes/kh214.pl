open my $fh, '<', \"a\nb\n" or die; { local $/; my $all = <$fh>; print length($all), ";" } print "\n";
