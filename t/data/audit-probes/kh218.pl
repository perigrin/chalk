sub rl { my $fh = shift; my $l = <$fh>; $l } open my $fh, '<', \"a\nb\nc" or die; { local $/ = undef; print "[", rl($fh), "]" } print "\n";
