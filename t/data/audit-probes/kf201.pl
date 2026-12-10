my %h = (a => 'ab'); my $n = grep { tr/a/A/ } values %h; print "[$n][$h{a}]\n";
