sub g { $_[0] =~ s/a/A/ } my %h = (a => 'ab'); for my $e (values %h) { g($e); print "[$e $h{a}]" } print "[$h{a}]\n";
