my %h = (k => 'ab'); $_ .= 'z' for (my $x = $h{k}); print "$h{k}\n";
