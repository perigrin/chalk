my %h = (k => 'ab'); for my $e ($h{k}) { $e =~ s/a/A/; print "$h{k} " } print "$h{k}\n";
