my %h = (k => 'aab'); for my $e ($h{k}) { my $c = ($e =~ s/a/A/g); print "$c $h{k} " } print "$h{k}\n";
