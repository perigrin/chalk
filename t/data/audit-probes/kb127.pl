sub counter { my $c = shift; return (sub { $c++ }, sub { $c }) } my ($i, $g) = counter(5); $i->(); $i->(); print $g->(), "\n";
