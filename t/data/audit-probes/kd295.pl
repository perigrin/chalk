my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e =~ s/a/A/; print "$x " } print "$h{k}\n";
