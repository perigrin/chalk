sub mk { my $n = shift; return sub { return $n++ } } my $a = mk(1); my $b = mk(10); print $a->(), $a->(), $b->(), $a->(), $b->(), "\n";
