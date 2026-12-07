sub mk { my $n = shift; return sub { return $n++ } } my $a = mk(5); my $b = mk(10); $a->(); print $a->(), $b->(), $a->(), "\n";
