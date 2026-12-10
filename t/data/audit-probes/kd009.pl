my $h = { k => 'ab' }; for (my $x = $h->{k}) { s/a/A/; print "$_ " } print "$h->{k}\n";
