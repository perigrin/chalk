my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e .= 'z'; my $f = sub { $x }; print $f->(), " " } print "$h{k}\n";
