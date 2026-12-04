my %h = (a => 1); my $g = sub { undef $h{a}; defined $_[0] ? "d" : "u" }; print $g->($h{a}), exists $h{a} ? "e" : "n", "\n";
