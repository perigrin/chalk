our %gh = (k => "aa"); for my $i (1, 2) { $gh{k} =~ s/a/b/; print "[$gh{k}]"; } print "|\n";
