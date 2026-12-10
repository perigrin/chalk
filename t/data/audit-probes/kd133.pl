my $p = 'id'; my $n = 'a'; my %h; $h{ $p . $n++ } = 1 for 1 .. 3; print join(',', sort keys %h), " $n\n";
