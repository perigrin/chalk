my %h = (a => 'ab'); for my $e (values %h, 'ef') { $e =~ s/./X/ unless $e eq 'ef' } print "[$h{a}]\n";
