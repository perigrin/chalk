my %h = (k => 'ab'); for my $e (my $x = $h{k}) { $e .= 'z'; my $g = sub { $x }; print $g->(), "\n" }
