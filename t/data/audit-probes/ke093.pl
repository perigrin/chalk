my %h = (a => 'ab'); for my $e (values %h) { $e =~ tr/a/A/; print "$h{a} " } print "$h{a}\n";
