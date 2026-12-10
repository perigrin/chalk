my %h; my $n = 0; $h{ $n++ } = $n for 1 .. 3; print join(',', map { "$_=$h{$_}" } sort keys %h), "\n";
