my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e =~ s/a/A/ for 1; print "$x " } print "\n";
