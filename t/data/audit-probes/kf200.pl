my %h = (a => 'ab', b => 'cd'); my $n = grep { s/a/A/ } @h{qw(a b)}; print "[$n][$h{a}$h{b}]\n";
