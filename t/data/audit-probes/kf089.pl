my $r = { a => 'ab' }; for my $e (values %$r) { $e =~ s/a/A/; print "[$e]" } print "[$r->{a}]\n";
