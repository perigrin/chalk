for my $i (1, 2) { eval { die "x$i\n" }; print $@ =~ s/\n//r; } print "|\n";
